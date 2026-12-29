#!/usr/bin/env node
// Deterministic zero-dependency pixel-art atlas generator, ZIP packager,
// SHA256 writer, and public-repo boundary scanner for Hoshivel/sr-balatro.

import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, "sr_balatro.json"), "utf8"));
const MOD_VERSION = manifest.version;
const ZIP_NAME = `sr-balatro-${MOD_VERSION}-smods.zip`;
const ZIP_TOP_DIR = "sr-balatro";

const CARD_W = 71;
const CARD_H = 95;
const ATLAS_COLS = 6;
const ATLAS_ROWS = 2;
const ATLAS_W = CARD_W * ATLAS_COLS; // 426
const ATLAS_H = CARD_H * ATLAS_ROWS; // 190
const ICON_SIZE = 34;

// Precompute CRC32 table (IEEE 802.3).
const CRC_TABLE = new Uint32Array(256);
for (let i = 0; i < 256; i++) {
  let c = i;
  for (let j = 0; j < 8; j++) {
    c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
  }
  CRC_TABLE[i] = c >>> 0;
}

function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  }
  return (c ^ 0xffffffff) >>> 0;
}

function hex(str, alpha = 255) {
  const clean = str.replace("#", "");
  return [
    parseInt(clean.slice(0, 2), 16),
    parseInt(clean.slice(2, 4), 16),
    parseInt(clean.slice(4, 6), 16),
    alpha,
  ];
}

class Canvas {
  constructor(width, height) {
    this.width = width;
    this.height = height;
    this.data = new Uint8Array(width * height * 4);
  }

  set(x, y, rgba) {
    const ix = Math.floor(x);
    const iy = Math.floor(y);
    if (ix < 0 || iy < 0 || ix >= this.width || iy >= this.height) return;
    const off = (iy * this.width + ix) * 4;
    if (rgba[3] === 255) {
      this.data[off] = rgba[0];
      this.data[off + 1] = rgba[1];
      this.data[off + 2] = rgba[2];
      this.data[off + 3] = 255;
    } else if (rgba[3] > 0) {
      const a = rgba[3] / 255;
      const inv = 1 - a;
      this.data[off] = Math.round(rgba[0] * a + this.data[off] * inv);
      this.data[off + 1] = Math.round(rgba[1] * a + this.data[off + 1] * inv);
      this.data[off + 2] = Math.round(rgba[2] * a + this.data[off + 2] * inv);
      this.data[off + 3] = Math.min(255, Math.round(rgba[3] + this.data[off + 3] * inv));
    }
  }

  rect(x, y, w, h, rgba) {
    for (let dy = 0; dy < h; dy++) {
      for (let dx = 0; dx < w; dx++) {
        this.set(x + dx, y + dy, rgba);
      }
    }
  }

  frame(x, y, w, h, rgba) {
    for (let dx = 0; dx < w; dx++) {
      this.set(x + dx, y, rgba);
      this.set(x + dx, y + h - 1, rgba);
    }
    for (let dy = 0; dy < h; dy++) {
      this.set(x, y + dy, rgba);
      this.set(x + w - 1, y + dy, rgba);
    }
  }

  circle(cx, cy, r, rgba, hollow = false, thickness = 1.5) {
    const r2 = r * r;
    const inner = Math.max(0, r - thickness);
    const inner2 = inner * inner;
    const x0 = Math.floor(cx - r - 1);
    const x1 = Math.ceil(cx + r + 1);
    const y0 = Math.floor(cy - r - 1);
    const y1 = Math.ceil(cy + r + 1);
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const d2 = (x - cx) * (x - cx) + (y - cy) * (y - cy);
        if (d2 <= r2 && (!hollow || d2 >= inner2)) {
          this.set(x, y, rgba);
        }
      }
    }
  }

  diamond(cx, cy, r, rgba) {
    for (let dy = -r; dy <= r; dy++) {
      for (let dx = -r; dx <= r; dx++) {
        if (Math.abs(dx) + Math.abs(dy) <= r) {
          this.set(cx + dx, cy + dy, rgba);
        }
      }
    }
  }

  line(x0, y0, x1, y1, rgba, width = 1) {
    const steps = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
    const half = Math.floor(width / 2);
    for (let i = 0; i <= steps; i++) {
      const t = i / steps;
      const x = Math.round(x0 + (x1 - x0) * t);
      const y = Math.round(y0 + (y1 - y0) * t);
      this.rect(x - half, y - half, width, width, rgba);
    }
  }

  scale2x() {
    const out = new Canvas(this.width * 2, this.height * 2);
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const src = (y * this.width + x) * 4;
        const rgba = [
          this.data[src],
          this.data[src + 1],
          this.data[src + 2],
          this.data[src + 3],
        ];
        out.set(x * 2, y * 2, rgba);
        out.set(x * 2 + 1, y * 2, rgba);
        out.set(x * 2, y * 2 + 1, rgba);
        out.set(x * 2 + 1, y * 2 + 1, rgba);
      }
    }
    return out;
  }

  toPNG() {
    const raw = Buffer.alloc((this.width * 4 + 1) * this.height);
    for (let y = 0; y < this.height; y++) {
      const rowOff = y * (this.width * 4 + 1);
      raw[rowOff] = 0; // filter type 0 (None)
      const srcOff = y * this.width * 4;
      raw.set(this.data.subarray(srcOff, srcOff + this.width * 4), rowOff + 1);
    }

    const compressed = zlib.deflateSync(raw, { level: 9 });
    const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

    function chunk(type, payload) {
      const typeBuf = Buffer.from(type, "ascii");
      const lenBuf = Buffer.alloc(4);
      lenBuf.writeUInt32BE(payload.length, 0);
      const crcInput = Buffer.concat([typeBuf, payload]);
      const crcBuf = Buffer.alloc(4);
      crcBuf.writeUInt32BE(crc32(crcInput), 0);
      return Buffer.concat([lenBuf, typeBuf, payload, crcBuf]);
    }

    const ihdr = Buffer.alloc(13);
    ihdr.writeUInt32BE(this.width, 0);
    ihdr.writeUInt32BE(this.height, 4);
    ihdr[8] = 8; // bit depth
    ihdr[9] = 6; // RGBA
    ihdr[10] = 0;
    ihdr[11] = 0;
    ihdr[12] = 0;

    return Buffer.concat([
      sig,
      chunk("IHDR", ihdr),
      chunk("IDAT", compressed),
      chunk("IEND", Buffer.alloc(0)),
    ]);
  }
}

function drawCardBase(canvas, ox, oy, bgDark, bgMid, border, corner) {
  // Transparent 1px rounded corner mask via card interior fill.
  for (let y = 0; y < CARD_H; y++) {
    for (let x = 0; x < CARD_W; x++) {
      const isCornerCut =
        (x === 0 && (y === 0 || y === 1 || y === CARD_H - 1 || y === CARD_H - 2)) ||
        (x === 1 && (y === 0 || y === CARD_H - 1)) ||
        (x === CARD_W - 1 && (y === 0 || y === 1 || y === CARD_H - 1 || y === CARD_H - 2)) ||
        (x === CARD_W - 2 && (y === 0 || y === CARD_H - 1));
      if (isCornerCut) continue;

      const dBorder = Math.min(x, y, CARD_W - 1 - x, CARD_H - 1 - y);
      if (dBorder < 2) {
        canvas.set(ox + x, oy + y, border);
      } else if (dBorder < 5) {
        canvas.set(ox + x, oy + y, bgDark);
      } else {
        const band = ((x + y) % 10 === 0) ? 1 : 0;
        const grad = y / CARD_H;
        const col = [
          Math.min(255, Math.round(bgDark[0] * (1 - grad * 0.4) + bgMid[0] * (grad * 0.4) + band * 5)),
          Math.min(255, Math.round(bgDark[1] * (1 - grad * 0.4) + bgMid[1] * (grad * 0.4) + band * 5)),
          Math.min(255, Math.round(bgDark[2] * (1 - grad * 0.4) + bgMid[2] * (grad * 0.4) + band * 5)),
          255,
        ];
        canvas.set(ox + x, oy + y, col);
      }
    }
  }
  // Inner crisp hairline frame.
  canvas.frame(ox + 6, oy + 6, CARD_W - 12, CARD_H - 12, border);
  // Corner pips.
  canvas.diamond(ox + 12, oy + 12, 3, corner);
  canvas.diamond(ox + CARD_W - 13, oy + CARD_H - 13, 3, corner);
}

function drawFlame(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#3D0C0C"), hex("#7C1D12"), hex("#F59E0B"), hex("#FDE68A"));
  const cx = ox + 35;
  const cy = oy + 50;
  canvas.circle(cx, cy + 2, 21, hex("#7F1D1D", 200));
  canvas.circle(cx, cy + 4, 17, hex("#DC2626"));
  canvas.circle(cx - 2, cy + 1, 13, hex("#F97316"));
  // Flame tongues
  canvas.diamond(cx, cy - 15, 11, hex("#EF4444"));
  canvas.diamond(cx - 7, cy - 8, 7, hex("#F97316"));
  canvas.diamond(cx + 8, cy - 10, 6, hex("#F59E0B"));
  canvas.diamond(cx, cy - 6, 7, hex("#FACC15"));
  canvas.circle(cx, cy + 6, 6, hex("#FEF08A"));
  // Embers
  canvas.rect(cx - 16, cy - 22, 3, 3, hex("#FDE68A"));
  canvas.rect(cx + 13, cy - 26, 2, 2, hex("#F59E0B"));
  canvas.rect(cx + 17, cy - 16, 2, 2, hex("#FEF08A"));
  canvas.rect(cx - 14, cy + 18, 2, 2, hex("#F97316"));
}

function drawFrost(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#082F49"), hex("#0C4A6E"), hex("#7DD3FC"), hex("#E0F2FE"));
  const cx = ox + 35;
  const cy = oy + 47;
  canvas.circle(cx, cy, 22, hex("#0369A1", 180));
  // Central crystal diamond
  canvas.diamond(cx, cy, 18, hex("#38BDF8"));
  canvas.diamond(cx, cy, 12, hex("#BAE6FD"));
  canvas.diamond(cx, cy, 6, hex("#F0F9FF"));
  // Snowflake arms
  canvas.line(cx, cy - 26, cx, cy + 26, hex("#E0F2FE"), 2);
  canvas.line(cx - 22, cy, cx + 22, cy, hex("#E0F2FE"), 2);
  canvas.line(cx - 16, cy - 16, cx + 16, cy + 16, hex("#7DD3FC"), 2);
  canvas.line(cx - 16, cy + 16, cx + 16, cy - 16, hex("#7DD3FC"), 2);
  // Shards
  canvas.rect(cx - 2, cy - 28, 4, 4, hex("#FFFFFF"));
  canvas.rect(cx - 2, cy + 24, 4, 4, hex("#FFFFFF"));
  canvas.diamond(cx - 19, cy - 19, 3, hex("#BAE6FD"));
  canvas.diamond(cx + 19, cy + 19, 3, hex("#BAE6FD"));
}

function drawWall(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#292524"), hex("#44403C"), hex("#D97706"), hex("#FCD34D"));
  const cx = ox + 35;
  const cy = oy + 48;
  // Shield silhouette
  canvas.rect(cx - 17, cy - 19, 34, 24, hex("#92400E"));
  canvas.diamond(cx, cy + 6, 17, hex("#92400E"));
  canvas.rect(cx - 14, cy - 16, 28, 20, hex("#B45309"));
  canvas.diamond(cx, cy + 6, 13, hex("#D97706"));
  // Battlements / crenellations
  canvas.rect(cx - 16, cy - 24, 7, 7, hex("#F59E0B"));
  canvas.rect(cx - 4, cy - 26, 8, 9, hex("#FCD34D"));
  canvas.rect(cx + 9, cy - 24, 7, 7, hex("#F59E0B"));
  // Inner iron cross brace
  canvas.line(cx, cy - 14, cx, cy + 17, hex("#FEF3C7"), 2);
  canvas.line(cx - 11, cy - 3, cx + 11, cy - 3, hex("#FEF3C7"), 2);
  canvas.rect(cx - 5, cy - 9, 10, 10, hex("#44403C"));
  canvas.diamond(cx, cy - 4, 4, hex("#FBBF24"));
}

function drawVine(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#052E16"), hex("#14532D"), hex("#4ADE80"), hex("#BBF7D0"));
  const cx = ox + 35;
  const cy = oy + 47;
  canvas.circle(cx, cy, 22, hex("#166534", 190));
  // Winding vine spiral
  canvas.line(cx - 16, cy + 20, cx - 6, cy + 6, hex("#22C55E"), 3);
  canvas.line(cx - 6, cy + 6, cx + 8, cy - 2, hex("#4ADE80"), 3);
  canvas.line(cx + 8, cy - 2, cx + 14, cy - 18, hex("#86EFAC"), 3);
  canvas.line(cx - 10, cy - 16, cx + 4, cy - 6, hex("#22C55E"), 2);
  // Leaves
  canvas.diamond(cx - 10, cy - 2, 7, hex("#4ADE80"));
  canvas.diamond(cx - 10, cy - 2, 3, hex("#DCFCE7"));
  canvas.diamond(cx + 12, cy + 8, 7, hex("#22C55E"));
  canvas.diamond(cx + 12, cy + 8, 3, hex("#BBF7D0"));
  canvas.diamond(cx + 4, cy - 16, 6, hex("#86EFAC"));
  // Thorns
  canvas.rect(cx - 18, cy + 12, 3, 3, hex("#FACC15"));
  canvas.rect(cx + 16, cy - 8, 3, 3, hex("#FACC15"));
  canvas.rect(cx + 2, cy + 15, 3, 3, hex("#FDE047"));
}

function drawRift(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#1E1B4B"), hex("#312E81"), hex("#A78BFA"), hex("#DDD6FE"));
  const cx = ox + 35;
  const cy = oy + 47;
  // Concentric portal shockwave rings
  canvas.circle(cx, cy, 24, hex("#6D28D9"), true, 2.5);
  canvas.circle(cx, cy, 18, hex("#8B5CF6"), true, 2.2);
  canvas.circle(cx, cy, 12, hex("#C4B5FD"), true, 2);
  canvas.circle(cx, cy, 6, hex("#FFFFFF"));
  // Diagonal rift crack
  canvas.line(cx - 20, cy + 20, cx - 6, cy + 2, hex("#F5F3FF"), 2);
  canvas.line(cx - 6, cy + 2, cx + 5, cy - 3, hex("#A78BFA"), 3);
  canvas.line(cx + 5, cy - 3, cx + 20, cy - 22, hex("#FFFFFF"), 2);
  // Shockwave sparks
  canvas.diamond(cx - 18, cy - 12, 3, hex("#C4B5FD"));
  canvas.diamond(cx + 17, cy + 14, 3, hex("#DDD6FE"));
}

function drawTree(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#0B0F1A"), hex("#1E293B"), hex("#F59E0B"), hex("#FEF08A"));
  const cx = ox + 35;
  const cy = oy + 46;
  // Astrolabe gold rings
  canvas.circle(cx, cy, 24, hex("#B45309"), true, 2);
  canvas.circle(cx, cy, 19, hex("#F59E0B"), true, 1.8);
  canvas.line(cx - 25, cy + 6, cx + 25, cy - 6, hex("#FCD34D"), 1);
  // Trunk & roots
  canvas.line(cx, cy + 24, cx, cy - 6, hex("#F59E0B"), 4);
  canvas.line(cx, cy + 16, cx - 13, cy + 25, hex("#D97706"), 2);
  canvas.line(cx, cy + 16, cx + 13, cy + 25, hex("#D97706"), 2);
  // Branches
  canvas.line(cx, cy + 2, cx - 14, cy - 10, hex("#FBBF24"), 2);
  canvas.line(cx, cy + 2, cx + 14, cy - 10, hex("#FBBF24"), 2);
  canvas.line(cx, cy - 4, cx - 8, cy - 20, hex("#FDE68A"), 2);
  canvas.line(cx, cy - 4, cx + 8, cy - 20, hex("#FDE68A"), 2);
  // Elemental star nodes on canopy
  canvas.diamond(cx - 14, cy - 11, 4, hex("#EF4444")); // Flame
  canvas.diamond(cx + 14, cy - 11, 4, hex("#38BDF8")); // Frost
  canvas.diamond(cx - 8, cy - 20, 4, hex("#4ADE80"));  // Vine
  canvas.diamond(cx + 8, cy - 20, 4, hex("#A78BFA"));  // Rift
  canvas.diamond(cx, cy - 13, 5, hex("#FFFFFF"));      // Core star
}

function drawAstrolabeDeck(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#0F172A"), hex("#1E3A5F"), hex("#F59E0B"), hex("#FDE68A"));
  const cx = ox + 35;
  const cy = oy + 47;
  canvas.circle(cx, cy, 22, hex("#D97706"), true, 2);
  canvas.circle(cx, cy, 15, hex("#FBBF24"), true, 1.8);
  canvas.line(cx, cy - 26, cx, cy + 26, hex("#FDE68A"), 2);
  canvas.line(cx - 23, cy, cx + 23, cy, hex("#FDE68A"), 2);
  canvas.line(cx - 16, cy - 16, cx + 16, cy + 16, hex("#38BDF8"), 1);
  canvas.line(cx - 16, cy + 16, cx + 16, cy - 16, hex("#F59E0B"), 1);
  canvas.diamond(cx, cy, 8, hex("#FEF08A"));
  canvas.diamond(cx, cy, 4, hex("#0F172A"));
  // Decorative corner arcs
  canvas.rect(ox + 12, oy + 20, 4, 2, hex("#93C5FD"));
  canvas.rect(ox + 55, oy + 20, 4, 2, hex("#93C5FD"));
  canvas.rect(ox + 12, oy + 73, 4, 2, hex("#93C5FD"));
  canvas.rect(ox + 55, oy + 73, 4, 2, hex("#93C5FD"));
}

function drawFrostfireDeck(canvas, ox, oy) {
  drawCardBase(canvas, ox, oy, hex("#172554"), hex("#450A0A"), hex("#E2E8F0"), hex("#FFFFFF"));
  // Diagonal frost (top-left) vs flame (bottom-right) split inside frame
  for (let y = 7; y < CARD_H - 7; y++) {
    for (let x = 7; x < CARD_W - 7; x++) {
      const split = x * 1.15 + y;
      if (Math.abs(split - 88) < 3) {
        canvas.set(ox + x, oy + y, hex("#FFFFFF"));
      } else if (split < 88) {
        canvas.set(ox + x, oy + y, (x + y) % 6 === 0 ? hex("#0284C7") : hex("#0C4A6E"));
      } else {
        canvas.set(ox + x, oy + y, (x + y) % 6 === 0 ? hex("#EA580C") : hex("#7F1D1D"));
      }
    }
  }
  canvas.diamond(ox + 23, oy + 28, 9, hex("#7DD3FC"));
  canvas.diamond(ox + 23, oy + 28, 4, hex("#F0F9FF"));
  canvas.diamond(ox + 48, oy + 66, 9, hex("#FB923C"));
  canvas.diamond(ox + 48, oy + 66, 4, hex("#FEF08A"));
  canvas.diamond(ox + 35, oy + 47, 5, hex("#FFFFFF"));
}

function drawCrest(canvas, ox, oy, bgDark, bgMid, accent, secondary) {
  drawCardBase(canvas, ox, oy, bgDark, bgMid, accent, secondary);
  const cx = ox + 35;
  const cy = oy + 47;
  canvas.circle(cx, cy, 20, accent, true, 2);
  canvas.diamond(cx, cy, 14, secondary);
  canvas.diamond(cx, cy, 9, bgDark);
  canvas.diamond(cx, cy, 5, accent);
  canvas.line(cx, cy - 22, cx, cy + 22, secondary, 1);
  canvas.line(cx - 20, cy, cx + 20, cy, secondary, 1);
}

function buildAtlas() {
  const atlas = new Canvas(ATLAS_W, ATLAS_H);
  // Row 0: 6 Jokers
  drawFlame(atlas, 0 * CARD_W, 0);
  drawFrost(atlas, 1 * CARD_W, 0);
  drawWall(atlas, 2 * CARD_W, 0);
  drawVine(atlas, 3 * CARD_W, 0);
  drawRift(atlas, 4 * CARD_W, 0);
  drawTree(atlas, 5 * CARD_W, 0);
  // Row 1: 2 Decks + 4 distinct elemental crest frames
  drawAstrolabeDeck(atlas, 0 * CARD_W, CARD_H);
  drawFrostfireDeck(atlas, 1 * CARD_W, CARD_H);
  drawCrest(atlas, 2 * CARD_W, CARD_H, hex("#2A0F10"), hex("#143B21"), hex("#F97316"), hex("#4ADE80"));
  drawCrest(atlas, 3 * CARD_W, CARD_H, hex("#082F49"), hex("#2E1065"), hex("#38BDF8"), hex("#A78BFA"));
  drawCrest(atlas, 4 * CARD_W, CARD_H, hex("#292524"), hex("#422006"), hex("#D97706"), hex("#FDE68A"));
  drawCrest(atlas, 5 * CARD_W, CARD_H, hex("#0B0F1A"), hex("#1E293B"), hex("#FBBF24"), hex("#FFFFFF"));
  return atlas;
}

function buildIcon() {
  const icon = new Canvas(ICON_SIZE, ICON_SIZE);
  const bg = hex("#0F172A");
  const gold = hex("#F59E0B");
  const lightGold = hex("#FEF08A");
  for (let y = 0; y < ICON_SIZE; y++) {
    for (let x = 0; x < ICON_SIZE; x++) {
      const d = Math.min(x, y, ICON_SIZE - 1 - x, ICON_SIZE - 1 - y);
      if (d === 0 && (x === 0 || x === ICON_SIZE - 1) && (y === 0 || y === ICON_SIZE - 1)) continue;
      icon.set(x, y, d < 2 ? gold : bg);
    }
  }
  const cx = 17;
  const cy = 17;
  icon.circle(cx, cy, 11, gold, true, 1.5);
  icon.line(cx, cy - 11, cx, cy + 11, lightGold, 1);
  icon.line(cx - 11, cy, cx + 11, cy, lightGold, 1);
  icon.diamond(cx, cy - 6, 3, hex("#EF4444"));
  icon.diamond(cx + 6, cy, 3, hex("#38BDF8"));
  icon.diamond(cx - 6, cy, 3, hex("#4ADE80"));
  icon.diamond(cx, cy + 6, 3, hex("#A78BFA"));
  icon.diamond(cx, cy, 3, hex("#FFFFFF"));
  return icon;
}

// Deterministic ZIP writer (sorted entries, fixed DOS timestamp 2026-01-01 00:00:00, deflate).
function dosDateTime() {
  const dosTime = 0x0000;
  const dosDate = ((2026 - 1980) << 9) | (1 << 5) | 1;
  return { dosTime, dosDate };
}

function asciiCompare(a, b) {
  return a < b ? -1 : a > b ? 1 : 0;
}

function createZip(entries) {
  const sorted = [...entries].sort((a, b) => asciiCompare(a.name, b.name));
  const { dosTime, dosDate } = dosDateTime();
  const localParts = [];
  const centralParts = [];
  let offset = 0;

  for (const entry of sorted) {
    const nameBuf = Buffer.from(entry.name, "utf8");
    const data = entry.data;
    const crc = crc32(data);
    const compressed = zlib.deflateRawSync(data, { level: 9 });
    const useDeflate = compressed.length < data.length;
    const method = useDeflate ? 8 : 0;
    const payload = useDeflate ? compressed : data;

    const lfh = Buffer.alloc(30);
    lfh.writeUInt32LE(0x04034b50, 0);
    lfh.writeUInt16LE(20, 4); // version needed
    lfh.writeUInt16LE(0x0800, 6); // UTF-8 flag
    lfh.writeUInt16LE(method, 8);
    lfh.writeUInt16LE(dosTime, 10);
    lfh.writeUInt16LE(dosDate, 12);
    lfh.writeUInt32LE(crc, 14);
    lfh.writeUInt32LE(payload.length, 18);
    lfh.writeUInt32LE(data.length, 22);
    lfh.writeUInt16LE(nameBuf.length, 26);
    lfh.writeUInt16LE(0, 28);

    localParts.push(lfh, nameBuf, payload);

    const cdh = Buffer.alloc(46);
    cdh.writeUInt32LE(0x02014b50, 0);
    cdh.writeUInt16LE(20, 4); // version made by
    cdh.writeUInt16LE(20, 6); // version needed
    cdh.writeUInt16LE(0x0800, 8); // UTF-8 flag
    cdh.writeUInt16LE(method, 10);
    cdh.writeUInt16LE(dosTime, 12);
    cdh.writeUInt16LE(dosDate, 14);
    cdh.writeUInt32LE(crc, 16);
    cdh.writeUInt32LE(payload.length, 20);
    cdh.writeUInt32LE(data.length, 24);
    cdh.writeUInt16LE(nameBuf.length, 28);
    cdh.writeUInt16LE(0, 30);
    cdh.writeUInt16LE(0, 32);
    cdh.writeUInt16LE(0, 34);
    cdh.writeUInt16LE(0, 36);
    cdh.writeUInt32LE(0, 38);
    cdh.writeUInt32LE(offset, 42);

    centralParts.push(cdh, nameBuf);
    offset += lfh.length + nameBuf.length + payload.length;
  }

  const centralSize = centralParts.reduce((s, b) => s + b.length, 0);
  const eocd = Buffer.alloc(22);
  eocd.writeUInt32LE(0x06054b50, 0);
  eocd.writeUInt16LE(0, 4);
  eocd.writeUInt16LE(0, 6);
  eocd.writeUInt16LE(sorted.length, 8);
  eocd.writeUInt16LE(sorted.length, 10);
  eocd.writeUInt32LE(centralSize, 12);
  eocd.writeUInt32LE(offset, 16);
  eocd.writeUInt16LE(0, 20);

  return Buffer.concat([...localParts, ...centralParts, eocd]);
}

function walkFiles(dir, ignoreDirs = new Set([".git", "dist", "node_modules"])) {
  const results = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      if (!ignoreDirs.has(entry.name)) {
        results.push(...walkFiles(full, ignoreDirs));
      }
    } else if (entry.isFile()) {
      results.push(full);
    }
  }
  return results;
}

// Strict public-repo boundary scan across text files.
function runBoundaryScan() {
  const forbidden = [
    {
      label: "private repo ref",
      re: new RegExp("hoshi" + "-(data|deploy|identity|mail|admin|svc|build|ci-self|standards|platform-sdk|platform-standards|platform-hoshiki)", "i"),
    },
    { label: "private workspace path", re: new RegExp("work" + "space/", "i") },
    { label: "dotenv reference", re: new RegExp("(^|[^a-zA-Z0-9])\\." + "env(\\.[a-z]+)?($|[^a-zA-Z0-9])") },
    { label: "private key block", re: new RegExp("BEGIN " + "(RSA |EC |OPENSSH )?PRIVATE KEY") },
    { label: "github token", re: new RegExp("(ghp|gho|ghs|github_pat)_[A-Za-z0-9_]{20,}") },
    { label: "private RFC1918 IP", re: /\b(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3})\b/ },
    { label: "internal host suffix", re: /\.(internal|localdomain|corp|lan)\b/i },
  ];

  const textExts = new Set([".lua", ".json", ".mjs", ".js", ".md", ".yml", ".yaml", ".txt", ".sh", ".py", ".toml"]);
  const violations = [];
  for (const file of walkFiles(ROOT)) {
    const rel = path.relative(ROOT, file).replaceAll("\\", "/");
    const ext = path.extname(file).toLowerCase();
    if (!textExts.has(ext) && path.basename(file) !== ".gitignore") continue;
    const content = fs.readFileSync(file, "utf8");
    const lines = content.split(/\r?\n/);
    for (let i = 0; i < lines.length; i++) {
      for (const rule of forbidden) {
        if (rule.re.test(lines[i])) {
          violations.push(`${rel}:${i + 1} [${rule.label}]`);
        }
      }
    }
  }
  if (violations.length > 0) {
    console.error("Boundary scan FAILED:");
    for (const v of violations) console.error("  - " + v);
    process.exit(1);
  }
  console.log("[OK] Public-repo boundary scan passed");
}

function writeFileEnsureDir(filePath, content) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, content);
}

function main() {
  // 1. Generate deterministic 1x & 2x pixel-art atlases and icons.
  const atlas1x = buildAtlas();
  const atlas2x = atlas1x.scale2x();
  const icon1x = buildIcon();
  const icon2x = icon1x.scale2x();

  writeFileEnsureDir(path.join(ROOT, "assets/1x/sr_atlas.png"), atlas1x.toPNG());
  writeFileEnsureDir(path.join(ROOT, "assets/2x/sr_atlas.png"), atlas2x.toPNG());
  writeFileEnsureDir(path.join(ROOT, "assets/1x/sr_icon.png"), icon1x.toPNG());
  writeFileEnsureDir(path.join(ROOT, "assets/2x/sr_icon.png"), icon2x.toPNG());
  console.log("[OK] Generated assets/1x and assets/2x PNGs");

  // 2. Run strict public-repo boundary scan before packaging.
  runBoundaryScan();

  // 3. Collect release package files in deterministic sorted order.
  const pkgFiles = [
    "sr_balatro.json",
    "main.lua",
    "LICENSE",
    "README.md",
  ];
  for (const sub of ["src", "localization", "assets/1x", "assets/2x"]) {
    const dir = path.join(ROOT, sub);
    if (!fs.existsSync(dir)) continue;
    for (const name of fs.readdirSync(dir).sort()) {
      const full = path.join(dir, name);
      if (fs.statSync(full).isFile()) {
        pkgFiles.push(path.posix.join(sub, name));
      }
    }
  }

  const entries = pkgFiles.map((rel) => {
    const full = path.join(ROOT, rel);
    if (!fs.existsSync(full)) {
      throw new Error(`Missing required package file: ${rel}`);
    }
    return {
      name: `${ZIP_TOP_DIR}/${rel}`,
      data: fs.readFileSync(full),
    };
  });

  const zipBuf = createZip(entries);
  const distDir = path.join(ROOT, "dist");
  fs.mkdirSync(distDir, { recursive: true });
  const zipPath = path.join(distDir, ZIP_NAME);
  fs.writeFileSync(zipPath, zipBuf);

  const sha = crypto.createHash("sha256").update(zipBuf).digest("hex");
  const sumsPath = path.join(distDir, "SHA256SUMS.txt");
  fs.writeFileSync(sumsPath, `${sha}  ${ZIP_NAME}\n`);

  console.log(`[OK] Packaged dist/${ZIP_NAME} (${zipBuf.length} bytes, ${entries.length} files)`);
  console.log(`[OK] Wrote dist/SHA256SUMS.txt (${sha})`);
}

main();
