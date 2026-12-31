#!/usr/bin/env node
// Generates three crisp 1280x720 showcase preview PNGs from the v1.0.0 pixel-art atlases.
// Zero npm dependencies. Usage: node scripts/render-previews.mjs --out <output-dir>

import fs from "node:fs";
import path from "node:path";
import { buildAllAtlases, Canvas, hex, CARD_W, CARD_H, BLIND_SIZE } from "./gen-assets.mjs";

const W = 1280;
const H = 720;

// Compact 5x7 crisp bitmap font (uppercase + digits + symbols including | and _).
const FONT5X7 = {
  " ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
  A: ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
  B: ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
  C: ["01110", "10001", "10000", "10000", "10000", "10001", "01110"],
  D: ["11100", "10010", "10001", "10001", "10001", "10010", "11100"],
  E: ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
  F: ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
  G: ["01110", "10001", "10000", "10111", "10001", "10001", "01110"],
  H: ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
  I: ["01110", "00100", "00100", "00100", "00100", "00100", "01110"],
  J: ["00111", "00010", "00010", "00010", "10010", "10010", "01100"],
  K: ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
  L: ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
  M: ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
  N: ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
  O: ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
  P: ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
  Q: ["01110", "10001", "10001", "10001", "10101", "10010", "01101"],
  R: ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
  S: ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
  T: ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
  U: ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
  V: ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
  W: ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
  X: ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
  Y: ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
  Z: ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
  0: ["01110", "10011", "10101", "10101", "11001", "10001", "01110"],
  1: ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
  2: ["01110", "10001", "00001", "00110", "01000", "10000", "11111"],
  3: ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
  4: ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
  5: ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
  6: ["01110", "10000", "11110", "10001", "10001", "10001", "01110"],
  7: ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
  8: ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
  9: ["01110", "10001", "10001", "01111", "00001", "00001", "01110"],
  ".": ["00000", "00000", "00000", "00000", "00000", "01100", "01100"],
  ",": ["00000", "00000", "00000", "00000", "00100", "00100", "01000"],
  ":": ["00000", "00100", "00100", "00000", "00100", "00100", "00000"],
  "-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
  "+": ["00000", "00100", "00100", "11111", "00100", "00100", "00000"],
  "/": ["00001", "00010", "00010", "00100", "01000", "01000", "10000"],
  "(": ["00010", "00100", "01000", "01000", "01000", "00100", "00010"],
  ")": ["01000", "00100", "00010", "00010", "00010", "00100", "01000"],
  "&": ["01100", "10010", "01100", "01010", "10001", "10010", "01101"],
  "!": ["00100", "00100", "00100", "00100", "00100", "00000", "00100"],
  "$": ["00100", "01111", "10100", "01110", "00101", "11110", "00100"],
  "%": ["11001", "11010", "00010", "00100", "01000", "01011", "10011"],
  ">": ["10000", "01000", "00100", "00010", "00100", "01000", "10000"],
  "|": ["00100", "00100", "00100", "00100", "00100", "00100", "00100"],
  "_": ["00000", "00000", "00000", "00000", "00000", "00000", "11111"],
};

function drawText(canvas, text, x, y, scale, color, shadow = true) {
  const up = text.toUpperCase();
  let cx = Math.floor(x);
  for (let i = 0; i < up.length; i++) {
    const glyph = FONT5X7[up[i]] || FONT5X7[" "];
    for (let r = 0; r < 7; r++) {
      for (let c = 0; c < 5; c++) {
        if (glyph[r][c] === "1") {
          if (shadow) canvas.rect(cx + c * scale + scale, y + r * scale + scale, scale, scale, hex("#070912", 180));
          canvas.rect(cx + c * scale, y + r * scale, scale, scale, color);
        }
      }
    }
    cx += 6 * scale;
  }
}

function textWidth(text, scale) {
  return Math.max(0, text.length * 6 * scale - scale);
}

function drawTextCentered(canvas, text, cx, y, scale, color) {
  drawText(canvas, text, Math.round(cx - textWidth(text, scale) / 2), y, scale, color);
}

function drawBackdrop(canvas, title, subtitle, headerH = 58) {
  for (let y = 0; y < H; y++) {
    const t = y / H;
    const baseR = Math.round(13 + t * 8);
    const baseG = Math.round(28 - t * 10);
    const baseB = Math.round(42 - t * 8);
    for (let x = 0; x < W; x++) {
      const wave = ((Math.floor((x + y * 0.45) / 24)) % 2 === 0) ? 4 : 0;
      canvas.set(x, y, [baseR + wave, baseG + wave, baseB + wave, 255]);
    }
  }
  canvas.rect(0, 0, W, headerH, hex("#0B1020", 232));
  canvas.rect(0, headerH, W, 2, hex("#D97706"));
  drawText(canvas, title, 26, 11, 3, hex("#FEF08A"));
  drawText(canvas, subtitle, 26, 39, 2, hex("#93C5FD"));
  drawText(canvas, "SR-BALATRO V1.0.0", W - textWidth("SR-BALATRO V1.0.0", 2) - 26, 22, 2, hex("#F59E0B"));
}

function extractCell(atlas, col, row, cw, ch) {
  const cell = new Canvas(cw, ch);
  for (let y = 0; y < ch; y++) {
    for (let x = 0; x < cw; x++) {
      cell.set(x, y, atlas.get(col * cw + x, row * ch + y));
    }
  }
  return cell;
}

// Alpha-accurate drop shadow so rounded cards and notched Vouchers cast crisp silhouette shadows.
function blitCardWithShadow(dest, cell, x, y, scale) {
  for (let sy = 0; sy < cell.height; sy++) {
    for (let sx = 0; sx < cell.width; sx++) {
      const a = cell.data[(sy * cell.width + sx) * 4 + 3];
      if (a > 0) {
        dest.rect(x + sx * scale + 5, y + sy * scale + 6, scale, scale, hex("#05070E", 125));
      }
    }
  }
  dest.blit(cell, x, y, scale);
}

function drawBadge(canvas, label, cx, y, bgHex, txtHex = "#FFFFFF") {
  const padX = 7;
  const tw = textWidth(label, 1);
  const bw = tw + padX * 2;
  const bx = Math.round(cx - bw / 2);
  canvas.rect(bx, y, bw, 13, hex("#090C18"));
  canvas.rect(bx + 1, y + 1, bw - 2, 11, hex(bgHex));
  drawText(canvas, label, bx + padX, y + 3, 1, hex(txtHex), false);
}

// Sheet 1: All 15 Jokers (5x3 crisp 2x showcase with clean non-overlapping badges)
function renderJokersShowcase(atlases) {
  const out = new Canvas(W, H);
  drawBackdrop(out, "SHATTERED REALMS: 15 ELEMENTAL JOKERS", "5 ICONIC HEROES (ROW 1) | 10 ELEMENTAL CHAIN ENGINES (ROWS 2-3)", 56);

  const meta = [
    ["HAKUTO", "RARE", "#DC2626"], ["SEKIEN", "RARE", "#DC2626"], ["SHADOW", "UNCOMMON", "#16A34A"],
    ["AOIRO", "UNCOMMON", "#16A34A"], ["KAIJIN", "UNCOMMON", "#16A34A"],
    ["GLACIAL BRIDGE", "COMMON", "#2563EB"], ["WILDFIRE ENGINE", "UNCOMMON", "#16A34A"], ["STEAM VENT", "UNCOMMON", "#16A34A"],
    ["TECTONIC WALL", "COMMON", "#2563EB"], ["RIFT CHASM", "RARE", "#DC2626"],
    ["STARLIGHT CONDUIT", "RARE", "#DC2626"], ["SHATTERED REALMS TREE", "LEGENDARY", "#9333EA"],
    ["BRIAR SNARE", "COMMON", "#2563EB"], ["ECLIPSE CATALYST", "RARE", "#DC2626"], ["ASTRAL FORGE", "UNCOMMON", "#16A34A"],
  ];

  const scale = 2;
  const cw = CARD_W * scale; // 142
  const ch = CARD_H * scale; // 190
  const colPitch = 242;
  const rowPitch = 218;
  const startX = Math.round((W - (colPitch * 4 + cw)) / 2);
  const startY = 74;

  meta.forEach(([name, rarity, badgeCol], idx) => {
    const col = idx % 5;
    const row = Math.floor(idx / 5);
    const x = startX + col * colPitch;
    const y = startY + row * rowPitch;
    const cell = extractCell(atlases.sr_jokers, col, row, CARD_W, CARD_H);
    const cx = x + cw / 2;

    drawBadge(out, rarity, cx, y - 14, badgeCol);
    blitCardWithShadow(out, cell, x, y, scale);
    drawTextCentered(out, name, cx, y + ch + 4, 1, hex("#F8FAFC"));
  });

  return out;
}

// Sheet 2: 5 Elemental Decks + 6 Astral Consumables + 4 Tiered Vouchers (clean vertical lane labels, zero overlap!)
function renderDecksConsumablesVouchers(atlases) {
  const out = new Canvas(W, H);
  drawBackdrop(out, "DECKS, ASTRAL CONSUMABLES & VOUCHERS", "5 REALM DECKS | 6 SRM_ASTRAL CARDS | 4 TIERED VOUCHERS", 54);

  const cw = CARD_W * 2; // 142
  const ch = CARD_H * 2; // 190

  const deckNames = ["ASTROLABE", "GLACIAL MIRROR", "WILDFIRE FORGE", "RIFT CHASM", "SHATTERED REALMS TREE"];
  const consNames = ["FROST SEAL", "WILDFIRE SCROLL", "RIFT SHIFT", "BRIAR BIND", "STORM CALL", "WORLD TREE SEED"];
  const voucherNames = ["ASTROLABE LENS", "CELESTIAL OBSERVATORY", "ELEMENTAL CRUCIBLE", "CATALYST NEXUS"];

  // Clean left category rail (x=14..114) so cards never collide with section headers!
  const drawRail = (y, h, title1, title2, colHex) => {
    out.rect(14, y, 96, h, hex("#0B1122", 220));
    out.frame(14, y, 96, h, hex(colHex));
    out.rect(14, y, 4, h, hex(colHex));
    drawTextCentered(out, title1, 64, y + Math.floor(h / 2) - 10, 1, hex(colHex));
    drawTextCentered(out, title2, 64, y + Math.floor(h / 2) + 4, 1, hex("#CBD5E1"));
  };

  // Row 1: 5 Realm Decks (y=66..256, label at 261)
  drawRail(66, 190, "5 REALM", "DECKS", "#FDE047");
  for (let i = 0; i < 5; i++) {
    const x = 148 + i * 226;
    const y = 66;
    blitCardWithShadow(out, extractCell(atlases.sr_decks, i, 0, CARD_W, CARD_H), x, y, 2);
    drawTextCentered(out, deckNames[i], x + cw / 2, y + ch + 5, 1, hex("#F8FAFC"));
  }

  // Row 2: 6 Astral Consumables (y=286..476, label at 481)
  drawRail(286, 190, "6 ASTRAL", "CARDS", "#C084FC");
  for (let i = 0; i < 6; i++) {
    const x = 128 + i * 190;
    const y = 286;
    blitCardWithShadow(out, extractCell(atlases.sr_consumables, i, 0, CARD_W, CARD_H), x, y, 2);
    drawTextCentered(out, consNames[i], x + cw / 2, y + ch + 5, 1, hex("#F3E8FF"));
  }

  // Row 3: 4 Tiered Vouchers (y=508..698, label at 703)
  drawRail(508, 190, "4 TIERED", "VOUCHERS", "#FB923C");
  const voucherXs = [164, 396, 756, 988];
  for (let i = 0; i < 4; i++) {
    const x = voucherXs[i];
    const y = 508;
    blitCardWithShadow(out, extractCell(atlases.sr_vouchers, i, 0, CARD_W, CARD_H), x, y, 2);
    drawTextCentered(out, voucherNames[i], x + cw / 2, y + ch + 3, 1, hex("#FEF08A"));
  }
  drawText(out, "->", 338, 594, 3, hex("#F59E0B"));
  drawText(out, "->", 930, 594, 3, hex("#F59E0B"));

  return out;
}

// Sheet 3: 3 Animated Boss Blinds (hero chip + animation filmstrip) + Mod Icon + 5x5 Chain Matrix
function renderBlindsAndMatrix(atlases) {
  const out = new Canvas(W, H);
  drawBackdrop(out, "BOSS BLINDS (21-FRAME ANIMATION) & CHAIN MATRIX", "3 ANIMATED BOSS BLINDS | MOD ICON | 5-ELEMENT SYNERGY MATRIX", 58);

  // Left panel: 3 Animated Boss Blinds + Mod Icon
  out.rect(24, 78, 564, 618, hex("#0E1529", 220));
  out.frame(24, 78, 564, 618, hex("#334155"));
  drawText(out, "3 BOSS BLINDS (ANIMATION_ATLAS 21 FRAMES)", 42, 92, 2, hex("#FDE047"));

  const blindsMeta = [
    { name: "STAR COLOSSUS", sub: "SHOWDOWN BOSS | HALVES BASE UNTIL 1 REACTION", col: "#F59E0B" },
    { name: "PERMAFROST SOVEREIGN", sub: "ANTE 2+ | DEBUFFS FACE CARDS UNTIL FLAME THAW", col: "#38BDF8" },
    { name: "ECLIPSE WARDEN", sub: "ANTE 3+ | 4+ CARDS -25% MULT & DRAINS MARKS", col: "#A855F7" },
  ];

  blindsMeta.forEach((b, row) => {
    const by = 130 + row * 150;
    out.rect(40, by, 532, 136, hex("#131D36"));
    out.frame(40, by, 532, 136, hex(b.col));

    const heroFrame = extractCell(atlases.sr_blinds, 0, row, BLIND_SIZE, BLIND_SIZE);
    out.blit(heroFrame, 54, by + 17, 3);

    drawText(out, b.name, 174, by + 14, 2, hex(b.col));
    drawText(out, b.sub, 174, by + 36, 1, hex("#CBD5E1"));

    const sampleFrames = [0, 4, 8, 12, 16];
    sampleFrames.forEach((fIdx, k) => {
      const fCell = extractCell(atlases.sr_blinds, fIdx, row, BLIND_SIZE, BLIND_SIZE);
      out.blit(fCell, 174 + k * 76, by + 56, 2);
    });
  });

  // Mod Icon showcase box at bottom of left panel
  out.rect(40, 584, 532, 96, hex("#131D36"));
  out.frame(40, 584, 532, 96, hex("#F59E0B"));
  out.blit(atlases.sr_icon, 56, 598, 2);
  drawText(out, "MOD ICON (34X34 / 68X68)", 144, 604, 2, hex("#FEF08A"));
  drawText(out, "SHATTERED REALMS TREE EMBLEM", 144, 628, 1, hex("#93C5FD"));
  drawText(out, "ZERO DEPENDENCIES | LUA 5.1 & LUAJIT VERIFIED", 144, 646, 1, hex("#86EFAC"));

  // Right panel: 5x5 Elemental Chain Reaction Synergy Matrix
  out.rect(608, 78, 648, 618, hex("#0E1529", 220));
  out.frame(608, 78, 648, 618, hex("#334155"));
  drawText(out, "ELEMENTAL CHAIN REACTION MATRIX", 628, 92, 2, hex("#FDE047"));

  const elems = [
    ["FLAME", "#EF4444"],
    ["FROST", "#38BDF8"],
    ["WALL", "#D97706"],
    ["VINE", "#22C55E"],
    ["RIFT", "#A855F7"],
  ];

  const matrixLabels = [
    ["WILDFIRE", "STEAM VENT", "ECLIPSE", "VINE BURN", "RIFT FLARE"],
    ["STEAM VENT", "SHATTER X1.5", "GLACIAL WALL", "FROST BRIAR", "DOUBLE FROST"],
    ["ECLIPSE", "GLACIAL WALL", "BASTION X1.25", "BRIAR STONE", "ECLIPSE"],
    ["VINE BURN", "FROST BRIAR", "BRIAR STONE", "BRIAR HEAL", "SNARE STEP"],
    ["RIFT FLARE", "DOUBLE FROST", "ECLIPSE", "SNARE STEP", "CHASM +X0.35"],
  ];

  const cellW = 104;
  const cellH = 56;
  const gx = 716;
  const gy = 156;

  elems.forEach(([label, col], i) => {
    drawBadge(out, label, gx + i * cellW + cellW / 2, gy - 22, col);
    drawBadge(out, label, gx - 46, gy + i * cellH + 21, col);
  });

  for (let r = 0; r < 5; r++) {
    for (let c = 0; c < 5; c++) {
      const cx = gx + c * cellW;
      const cy = gy + r * cellH;
      const isDiag = r === c;
      out.rect(cx + 2, cy + 2, cellW - 4, cellH - 4, isDiag ? hex("#1E293B") : hex("#141E38"));
      out.frame(cx + 2, cy + 2, cellW - 4, cellH - 4, isDiag ? hex(elems[r][1]) : hex("#334155"));
      const txt = matrixLabels[r][c];
      const parts = txt.split(" ");
      if (parts.length === 2) {
        drawTextCentered(out, parts[0], cx + cellW / 2, cy + 16, 1, hex("#F8FAFC"));
        drawTextCentered(out, parts[1], cx + cellW / 2, cy + 31, 1, hex("#FDE047"));
      } else {
        drawTextCentered(out, txt, cx + cellW / 2, cy + 24, 1, hex("#F8FAFC"));
      }
    }
  }

  out.rect(628, 462, 608, 218, hex("#131D36"));
  out.frame(628, 462, 608, 218, hex("#F59E0B"));
  drawText(out, "8 REACTIONS & 5 CURATED CHALLENGES", 644, 476, 2, hex("#FEF08A"));
  const lines = [
    "REACTIONS: WILDFIRE | VINE BURN | FROST SHATTER | STEAM VENT",
    "           WALL BASTION | BRIAR GROWTH | RIFT KNOCK | ECLIPSE",
    " ",
    "CHALLENGES:",
    "1. FROZEN BRIDGE        - HAKUTO + GLACIAL BRIDGE + FROST SEAL",
    "2. WILDFIRE CHAIN       - SEKIEN + AOIRO + ELEMENTAL CRUCIBLE",
    "3. RIFT ARCHITECT       - SHADOW + RIFT CHASM + 2X RIFT SHIFT",
    "4. FIVE-HERO CONVERGE   - ALL 5 ICONIC SHATTERED REALMS HEROES",
    "5. COLOSSUS GAUNTLET    - LEGENDARY TREE + WALL + STEAM VENT",
  ];
  lines.forEach((l, i) => {
    drawText(out, l, 644, 504 + i * 18, 1, i <= 1 ? hex("#7DD3FC") : (i === 3 ? hex("#FDE047") : hex("#E2E8F0")));
  });

  return out;
}

function main() {
  const args = process.argv.slice(2);
  let outDir = path.resolve("dist/previews");
  const idx = args.indexOf("--out");
  if (idx >= 0 && args[idx + 1]) {
    outDir = path.resolve(args[idx + 1]);
  }
  fs.mkdirSync(outDir, { recursive: true });
  const atlases = buildAllAtlases();

  const sheets = [
    ["01-jokers-showcase.png", renderJokersShowcase(atlases)],
    ["02-decks-consumables-vouchers.png", renderDecksConsumablesVouchers(atlases)],
    ["03-blinds-and-chain-matrix.png", renderBlindsAndMatrix(atlases)],
  ];
  for (const [name, canvas] of sheets) {
    const dest = path.join(outDir, name);
    fs.writeFileSync(dest, canvas.toPNG());
    console.log(`[OK] Rendered ${dest} (${canvas.width}x${canvas.height})`);
  }
}

main();
