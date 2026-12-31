#!/usr/bin/env node
// Hand-crafted deterministic 1x & 2x Balatro-authentic pixel-art atlas generator
// for Hoshivel/sr-balatro v1.0.0 (zero npm dependencies).

import zlib from "node:zlib";

export const CARD_W = 71;
export const CARD_H = 95;
export const BLIND_SIZE = 34;
export const BLIND_FRAMES = 21;
export const ICON_SIZE = 34;

export const ATLAS_SPECS = {
  sr_jokers:      { cols: 5,  rows: 3, cellW: CARD_W,     cellH: CARD_H },     // 355x285 (1x), 710x570 (2x)
  sr_decks:       { cols: 5,  rows: 1, cellW: CARD_W,     cellH: CARD_H },     // 355x95  (1x), 710x190 (2x)
  sr_consumables: { cols: 6,  rows: 1, cellW: CARD_W,     cellH: CARD_H },     // 426x95  (1x), 852x190 (2x)
  sr_vouchers:    { cols: 4,  rows: 1, cellW: CARD_W,     cellH: CARD_H },     // 284x95  (1x), 568x190 (2x)
  sr_blinds:      { cols: 21, rows: 3, cellW: BLIND_SIZE, cellH: BLIND_SIZE }, // 714x102 (1x), 1428x204 (2x)
  sr_icon:        { cols: 1,  rows: 1, cellW: ICON_SIZE,  cellH: ICON_SIZE },  // 34x34   (1x), 68x68   (2x)
};

// Precompute IEEE 802.3 CRC32 table for PNG encoding.
const CRC_TABLE = new Uint32Array(256);
for (let i = 0; i < 256; i++) {
  let c = i;
  for (let j = 0; j < 8; j++) {
    c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
  }
  CRC_TABLE[i] = c >>> 0;
}

export function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  }
  return (c ^ 0xffffffff) >>> 0;
}

export function hex(str, alpha = 255) {
  const clean = str.replace("#", "");
  return [
    parseInt(clean.slice(0, 2), 16),
    parseInt(clean.slice(2, 4), 16),
    parseInt(clean.slice(4, 6), 16),
    alpha,
  ];
}

function lerpColor(a, b, t) {
  const c = Math.max(0, Math.min(1, t));
  return [
    Math.round(a[0] + (b[0] - a[0]) * c),
    Math.round(a[1] + (b[1] - a[1]) * c),
    Math.round(a[2] + (b[2] - a[2]) * c),
    Math.round(a[3] + (b[3] - a[3]) * c),
  ];
}

// 4x4 Bayer matrix for authentic pixel-art ordered dithering.
const BAYER4 = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

// Deterministic PRNG (Mulberry32) for consistent starfields & ember dust.
function makeRng(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s + 0x6d2b79f5) >>> 0;
    let t = Math.imul(s ^ (s >>> 15), 1 | s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export class Canvas {
  constructor(width, height) {
    this.width = width;
    this.height = height;
    this.data = new Uint8Array(width * height * 4);
  }

  get(x, y) {
    const ix = Math.floor(x);
    const iy = Math.floor(y);
    if (ix < 0 || iy < 0 || ix >= this.width || iy >= this.height) return [0, 0, 0, 0];
    const off = (iy * this.width + ix) * 4;
    return [this.data[off], this.data[off + 1], this.data[off + 2], this.data[off + 3]];
  }

  set(x, y, rgba) {
    const ix = Math.floor(x);
    const iy = Math.floor(y);
    if (ix < 0 || iy < 0 || ix >= this.width || iy >= this.height) return;
    const off = (iy * this.width + ix) * 4;
    const alpha = rgba[3];
    if (alpha === 255) {
      this.data[off] = rgba[0];
      this.data[off + 1] = rgba[1];
      this.data[off + 2] = rgba[2];
      this.data[off + 3] = 255;
    } else if (alpha > 0) {
      const a = alpha / 255;
      const dstA = this.data[off + 3] / 255;
      const outA = a + dstA * (1 - a);
      if (outA > 0) {
        this.data[off] = Math.round((rgba[0] * a + this.data[off] * dstA * (1 - a)) / outA);
        this.data[off + 1] = Math.round((rgba[1] * a + this.data[off + 1] * dstA * (1 - a)) / outA);
        this.data[off + 2] = Math.round((rgba[2] * a + this.data[off + 2] * dstA * (1 - a)) / outA);
        this.data[off + 3] = Math.round(outA * 255);
      }
    }
  }

  clearRect(x, y, w, h) {
    for (let dy = 0; dy < h; dy++) {
      for (let dx = 0; dx < w; dx++) {
        const ix = Math.floor(x + dx);
        const iy = Math.floor(y + dy);
        if (ix < 0 || iy < 0 || ix >= this.width || iy >= this.height) continue;
        const off = (iy * this.width + ix) * 4;
        this.data[off] = 0;
        this.data[off + 1] = 0;
        this.data[off + 2] = 0;
        this.data[off + 3] = 0;
      }
    }
  }

  rect(x, y, w, h, rgba) {
    const x0 = Math.floor(x);
    const y0 = Math.floor(y);
    for (let dy = 0; dy < h; dy++) {
      for (let dx = 0; dx < w; dx++) {
        this.set(x0 + dx, y0 + dy, rgba);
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

  ditherV(x, y, w, h, colTop, colBot) {
    for (let dy = 0; dy < h; dy++) {
      const t = h > 1 ? dy / (h - 1) : 0;
      for (let dx = 0; dx < w; dx++) {
        const thresh = (BAYER4[(y + dy) & 3][(x + dx) & 3] + 0.5) / 16;
        this.set(x + dx, y + dy, t > thresh ? colBot : colTop);
      }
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
    for (let py = y0; py <= y1; py++) {
      for (let px = x0; px <= x1; px++) {
        const d2 = (px - cx) * (px - cx) + (py - cy) * (py - cy);
        if (d2 <= r2 && (!hollow || d2 >= inner2)) {
          this.set(px, py, rgba);
        }
      }
    }
  }

  ellipse(cx, cy, rx, ry, rgba, hollow = false, thickness = 1.5) {
    const x0 = Math.floor(cx - rx - 1);
    const x1 = Math.ceil(cx + rx + 1);
    const y0 = Math.floor(cy - ry - 1);
    const y1 = Math.ceil(cy + ry + 1);
    const irx = Math.max(0.5, rx - thickness);
    const iry = Math.max(0.5, ry - thickness);
    for (let py = y0; py <= y1; py++) {
      for (let px = x0; px <= x1; px++) {
        const nx = (px - cx) / rx;
        const ny = (py - cy) / ry;
        const d = nx * nx + ny * ny;
        if (d <= 1) {
          if (!hollow) {
            this.set(px, py, rgba);
          } else {
            const inx = (px - cx) / irx;
            const iny = (py - cy) / iry;
            if (inx * inx + iny * iny >= 1) this.set(px, py, rgba);
          }
        }
      }
    }
  }

  diamond(cx, cy, r, rgba) {
    const ir = Math.floor(r);
    for (let dy = -ir; dy <= ir; dy++) {
      for (let dx = -ir; dx <= ir; dx++) {
        if (Math.abs(dx) + Math.abs(dy) <= ir) {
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
      if (width === 1) {
        this.set(x, y, rgba);
      } else {
        this.rect(x - half, y - half, width, width, rgba);
      }
    }
  }

  poly(points, rgba) {
    if (points.length < 3) return;
    let minY = Infinity, maxY = -Infinity;
    for (const [, py] of points) {
      if (py < minY) minY = py;
      if (py > maxY) maxY = py;
    }
    const yStart = Math.max(0, Math.floor(minY));
    const yEnd = Math.min(this.height - 1, Math.ceil(maxY));
    for (let py = yStart; py <= yEnd; py++) {
      const nodes = [];
      let j = points.length - 1;
      for (let i = 0; i < points.length; i++) {
        const [xi, yi] = points[i];
        const [xj, yj] = points[j];
        if ((yi < py + 0.5 && yj >= py + 0.5) || (yj < py + 0.5 && yi >= py + 0.5)) {
          nodes.push(xi + ((py + 0.5 - yi) / (yj - yi)) * (xj - xi));
        }
        j = i;
      }
      nodes.sort((a, b) => a - b);
      for (let k = 0; k < nodes.length - 1; k += 2) {
        const x0 = Math.max(0, Math.ceil(nodes[k] - 0.5));
        const x1 = Math.min(this.width - 1, Math.floor(nodes[k + 1] - 0.5));
        for (let px = x0; px <= x1; px++) {
          this.set(px, py, rgba);
        }
      }
    }
  }

  // Draw a chunky 4-point star sparkle.
  sparkle(cx, cy, r, coreCol, rayCol) {
    this.line(cx - r, cy, cx + r, cy, rayCol, 1);
    this.line(cx, cy - r, cx, cy + r, rayCol, 1);
    this.set(cx, cy, coreCol);
    if (r >= 3) {
      this.set(cx - 1, cy, coreCol);
      this.set(cx + 1, cy, coreCol);
      this.set(cx, cy - 1, coreCol);
      this.set(cx, cy + 1, coreCol);
    }
  }

  // Draw a clean sprite layer with automatic 1px pixel-art ink outline and optional drop shadow.
  blitLayer(layer, ox, oy, outlineColor = null, shadowAlpha = 95, clip = null) {
    const minX = clip ? clip.x : 0;
    const minY = clip ? clip.y : 0;
    const maxX = clip ? clip.x + clip.w : this.width;
    const maxY = clip ? clip.y + clip.h : this.height;
    const inClip = (px, py) => px >= minX && py >= minY && px < maxX && py < maxY;

    if (shadowAlpha > 0) {
      for (let y = 0; y < layer.height; y++) {
        for (let x = 0; x < layer.width; x++) {
          const a = layer.data[(y * layer.width + x) * 4 + 3];
          if (a >= 180) {
            const tx = ox + x + 1;
            const ty = oy + y + 2;
            if (inClip(tx, ty)) this.set(tx, ty, [10, 8, 22, shadowAlpha]);
          }
        }
      }
    }

    if (outlineColor) {
      const dirs = [[-1, 0], [1, 0], [0, -1], [0, 1]];
      for (let y = 0; y < layer.height; y++) {
        for (let x = 0; x < layer.width; x++) {
          const a = layer.data[(y * layer.width + x) * 4 + 3];
          if (a >= 180) continue;
          let touches = false;
          for (const [dx, dy] of dirs) {
            const nx = x + dx;
            const ny = y + dy;
            if (nx >= 0 && ny >= 0 && nx < layer.width && ny < layer.height) {
              if (layer.data[(ny * layer.width + nx) * 4 + 3] >= 180) {
                touches = true;
                break;
              }
            }
          }
          if (touches && inClip(ox + x, oy + y)) {
            this.set(ox + x, oy + y, outlineColor);
          }
        }
      }
    }

    for (let y = 0; y < layer.height; y++) {
      for (let x = 0; x < layer.width; x++) {
        const off = (y * layer.width + x) * 4;
        const a = layer.data[off + 3];
        if (a > 0 && inClip(ox + x, oy + y)) {
          this.set(ox + x, oy + y, [layer.data[off], layer.data[off + 1], layer.data[off + 2], a]);
        }
      }
    }
  }

  blit(src, ox, oy, scale = 1) {
    for (let y = 0; y < src.height; y++) {
      for (let x = 0; x < src.width; x++) {
        const off = (y * src.width + x) * 4;
        const a = src.data[off + 3];
        if (a === 0) continue;
        const col = [src.data[off], src.data[off + 1], src.data[off + 2], a];
        if (scale === 1) {
          this.set(ox + x, oy + y, col);
        } else {
          this.rect(ox + x * scale, oy + y * scale, scale, scale, col);
        }
      }
    }
  }

  scale2x() {
    const out = new Canvas(this.width * 2, this.height * 2);
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const off = (y * this.width + x) * 4;
        const r = this.data[off], g = this.data[off + 1], b = this.data[off + 2], a = this.data[off + 3];
        const coords = [
          (y * 2 * out.width + x * 2) * 4,
          (y * 2 * out.width + x * 2 + 1) * 4,
          ((y * 2 + 1) * out.width + x * 2) * 4,
          ((y * 2 + 1) * out.width + x * 2 + 1) * 4,
        ];
        for (const dst of coords) {
          out.data[dst] = r;
          out.data[dst + 1] = g;
          out.data[dst + 2] = b;
          out.data[dst + 3] = a;
        }
      }
    }
    return out;
  }

  toPNG() {
    const raw = Buffer.alloc((this.width * 4 + 1) * this.height);
    for (let y = 0; y < this.height; y++) {
      const rowOff = y * (this.width * 4 + 1);
      raw[rowOff] = 0;
      const srcOff = y * this.width * 4;
      raw.set(this.data.subarray(srcOff, srcOff + this.width * 4), rowOff + 1);
    }

    const compressed = zlib.deflateSync(raw, { level: 9 });
    const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

    function chunk(type, payload) {
      const typeBuf = Buffer.from(type, "ascii");
      const lenBuf = Buffer.alloc(4);
      lenBuf.writeUInt32BE(payload.length, 0);
      const crcBuf = Buffer.alloc(4);
      crcBuf.writeUInt32BE(crc32(Buffer.concat([typeBuf, payload])), 0);
      return Buffer.concat([lenBuf, typeBuf, payload, crcBuf]);
    }

    const ihdr = Buffer.alloc(13);
    ihdr.writeUInt32BE(this.width, 0);
    ihdr.writeUInt32BE(this.height, 4);
    ihdr[8] = 8;
    ihdr[9] = 6;
    return Buffer.concat([sig, chunk("IHDR", ihdr), chunk("IDAT", compressed), chunk("IEND", Buffer.alloc(0))]);
  }
}

// Check whether pixel (x, y) lies outside the classic Balatro rounded card corner.
function isCardCornerCut(x, y, w = CARD_W, h = CARD_H) {
  const dx = Math.min(x, w - 1 - x);
  const dy = Math.min(y, h - 1 - y);
  return (dx === 0 && dy <= 2) || (dx === 1 && dy <= 1) || (dx === 2 && dy === 0);
}

// Draw a Balatro-authentic card frame with cream or gilded bezel, 3-band Bayer dithered sky,
// subtle starburst/diagonal texture, and corner filigree pips.
function drawJokerCardBase(canvas, ox, oy, theme) {
  const ink = hex("#14121E");
  const bezelHi = theme.bezelHi || hex("#F7F2E7");
  const bezelMid = theme.bezelMid || hex("#E6DEC8");
  const bezelLo = theme.bezelLo || hex("#BEB39A");
  const innerLine = theme.innerLine || hex("#2B2638");

  for (let y = 0; y < CARD_H; y++) {
    for (let x = 0; x < CARD_W; x++) {
      if (isCardCornerCut(x, y)) continue;
      const d = Math.min(x, y, CARD_W - 1 - x, CARD_H - 1 - y);
      const isCornerEdge =
        (Math.min(x, CARD_W - 1 - x) + Math.min(y, CARD_H - 1 - y) === 3);

      if (d === 0 || isCornerEdge) {
        canvas.set(ox + x, oy + y, ink);
      } else if (d <= 3) {
        // Beveled Balatro ivory/gold border (bright top/left, shaded bottom/right).
        if (x <= 3 || y <= 3) {
          canvas.set(ox + x, oy + y, d === 1 ? bezelHi : bezelMid);
        } else {
          canvas.set(ox + x, oy + y, d === 1 ? bezelLo : bezelMid);
        }
      } else if (d === 4) {
        canvas.set(ox + x, oy + y, innerLine);
      } else {
        // Inner artwork backdrop with Bayer 4x4 ordered dither between 3 rich tones.
        const ny = (y - 5) / (CARD_H - 11);
        const nx = (x - 35) / 30;
        const radial = Math.min(1, Math.sqrt(nx * nx + (ny - 0.45) * (ny - 0.45)) * 0.9);
        const thresh = (BAYER4[y & 3][x & 3] + 0.5) / 16;
        let col;
        if (ny < 0.5) {
          const t = ny * 2;
          col = t > thresh ? theme.bgMid : theme.bgTop;
        } else {
          const t = (ny - 0.5) * 2;
          col = t > thresh ? theme.bgBot : theme.bgMid;
        }
        // Subtle radial aura highlight near center.
        if (theme.aura && radial < 0.55 && ((1 - radial / 0.55) * 0.7 > thresh)) {
          col = lerpColor(col, theme.aura, 0.38);
        }
        canvas.set(ox + x, oy + y, col);
      }
    }
  }

  // Ornamental inner accent corners (Balatro Joker motif).
  const pip = theme.pip || hex("#F59E0B");
  const pipHi = theme.pipHi || hex("#FEF08A");
  const corners = [[9, 9], [CARD_W - 10, 9], [9, CARD_H - 10], [CARD_W - 10, CARD_H - 10]];
  for (const [cx, cy] of corners) {
    canvas.diamond(ox + cx, oy + cy, 2, pip);
    canvas.set(ox + cx, oy + cy, pipHi);
  }
  // Subtle inner filigree dots along top/bottom edge.
  for (let dx = 16; dx <= CARD_W - 17; dx += 6) {
    canvas.set(ox + dx, oy + 7, pip);
    canvas.set(ox + dx, oy + CARD_H - 8, pip);
  }

  // Optional deterministic starlight dust.
  if (theme.stars) {
    const rng = makeRng(theme.stars);
    for (let i = 0; i < 14; i++) {
      const sx = 8 + Math.floor(rng() * (CARD_W - 16));
      const sy = 9 + Math.floor(rng() * (CARD_H - 18));
      canvas.set(ox + sx, oy + sy, i % 3 === 0 ? hex("#FFFFFF", 210) : hex("#FDE68A", 140));
    }
  }
}

const ART_CLIP = (ox, oy) => ({ x: ox + 5, y: oy + 5, w: CARD_W - 10, h: CARD_H - 10 });

// Helper for crisp anime-inspired Balatro Hero busts with robes, layered hair, expressive eyes & pauldrons.
function drawHeroBustBase(layer, cfg) {
  const cx = 35;
  // Mantle / shoulders with layered shading & pauldrons
  layer.poly([[cx - 24, 88], [cx - 19, 57], [cx, 51], [cx + 19, 57], [cx + 24, 88]], cfg.robeDark);
  layer.poly([[cx - 19, 88], [cx - 14, 59], [cx, 54], [cx + 14, 59], [cx + 19, 88]], cfg.robeMid);
  // Subtle shoulder pauldron highlight bands
  layer.line(cx - 18, 59, cx - 10, 56, cfg.trim, 2);
  layer.line(cx + 10, 56, cx + 18, 59, cfg.trim, 2);
  // Collar & trim V + central chest gem
  layer.poly([[cx - 10, 55], [cx, 70], [cx + 10, 55], [cx + 6, 53], [cx, 63], [cx - 6, 53]], cfg.trim);
  layer.diamond(cx, 64, 3, cfg.gem);
  layer.set(cx, 63, hex("#FFFFFF"));

  // Tapered flowing back hair silhouette (with layered shadow & midtone)
  if (cfg.longHair) {
    layer.poly([
      [cx - 15, 25], [cx, 19], [cx + 15, 25],
      [cx + 18, 46], [cx + 15, 66], [cx + 10, 62],
      [cx - 10, 62], [cx - 15, 66], [cx - 18, 46],
    ], cfg.hairDark);
    layer.poly([
      [cx - 13, 26], [cx, 21], [cx + 13, 26],
      [cx + 15, 45], [cx + 12, 60], [cx - 12, 60], [cx - 15, 45],
    ], cfg.hairMid);
  }

  // Neck with chin shadow
  layer.rect(cx - 4, 48, 8, 8, cfg.skinShadow);
  layer.rect(cx - 3, 50, 6, 5, cfg.skin);

  // Face oval with crisp chin & cheek contour
  layer.ellipse(cx, 39, 10, 11, cfg.skinShadow);
  layer.ellipse(cx, 38, 9, 10, cfg.skin);
  layer.poly([[cx - 6, 44], [cx, 50], [cx + 6, 44]], cfg.skin);
  layer.rect(cx - 7, 42, 2, 1, cfg.skinHi);
  layer.rect(cx + 5, 42, 2, 1, cfg.skinHi);

  // Expressive pixel eyes with upper lash & specular catchlight
  if (!cfg.hideEyes) {
    layer.line(cx - 7, 36, cx - 3, 36, hex("#181425"), 1);
    layer.line(cx + 3, 36, cx + 7, 36, hex("#181425"), 1);
    layer.rect(cx - 6, 37, 4, 3, hex("#181425"));
    layer.rect(cx + 2, 37, 4, 3, hex("#181425"));
    layer.rect(cx - 5, 38, 3, 2, cfg.eye);
    layer.rect(cx + 2, 38, 3, 2, cfg.eye);
    layer.set(cx - 5, 38, hex("#FFFFFF"));
    layer.set(cx + 3, 38, hex("#FFFFFF"));
  }
  if (!cfg.maskLowerFace) {
    layer.line(cx - 2, 46, cx + 2, 46, cfg.skinShadow, 1);
  }
}

// =========================================================================
// 15 HAND-CRAFTED JOKERS (5x3 grid in sr_jokers.png)
// =========================================================================

// (0,0) Hakuto, Frost Mirror — silver-blue hair locks, frost lotus hairpin, faceted hexagonal mirror
function drawJokerHakuto(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#071D36"), bgMid: hex("#0E3C66"), bgBot: hex("#092240"),
    aura: hex("#38BDF8"), pip: hex("#38BDF8"), pipHi: hex("#E0F2FE"),
    bezelHi: hex("#F0F9FF"), bezelMid: hex("#D7ECFA"), bezelLo: hex("#94BBD6"),
    stars: 101,
  });
  // Background crystalline frost-mirror halo
  canvas.circle(ox + 35, oy + 40, 23, hex("#7DD3FC", 105), true, 1.5);
  canvas.diamond(ox + 35, oy + 40, 21, hex("#0284C7", 85));

  const fg = new Canvas(CARD_W, CARD_H);
  drawHeroBustBase(fg, {
    longHair: true,
    robeDark: hex("#0F2C4C"), robeMid: hex("#1E5080"),
    trim: hex("#7DD3FC"), gem: hex("#E0F2FE"),
    hairDark: hex("#64748B"), hairMid: hex("#CBD5E1"),
    skin: hex("#FDEEE2"), skinShadow: hex("#DFC2B0"), skinHi: hex("#FFF7F0"),
    eye: hex("#38BDF8"),
  });
  // Layered silver-white bangs with cool ice-blue shading streaks & tapered side locks
  fg.poly([[22, 36], [25, 22], [35, 18], [45, 22], [48, 36], [43, 30], [38, 35], [35, 29], [31, 35], [27, 30]], hex("#F1F5F9"));
  fg.line(27, 23, 43, 23, hex("#FFFFFF"), 1);
  fg.line(26, 26, 23, 56, hex("#94A3B8"), 2);
  fg.line(44, 26, 47, 56, hex("#94A3B8"), 2);
  fg.poly([[21, 44], [25, 44], [24, 65], [19, 60]], hex("#E2E8F0"));
  fg.poly([[45, 44], [49, 44], [51, 60], [46, 65]], hex("#E2E8F0"));
  // Frost lotus hairpin on right temple
  fg.diamond(45, 24, 4, hex("#38BDF8"));
  fg.diamond(45, 24, 2, hex("#FFFFFF"));
  // Delicate frost star emblem on robe
  fg.diamond(35, 76, 5, hex("#38BDF8"));
  fg.diamond(35, 76, 2, hex("#E0F2FE"));
  // Foreground floating Frost Mirror prism crystal (bottom-right)
  fg.poly([[45, 60], [56, 52], [62, 65], [56, 80], [45, 76]], hex("#0284C7"));
  fg.poly([[47, 61], [55, 55], [60, 65], [55, 77], [47, 74]], hex("#7DD3FC"));
  fg.poly([[49, 63], [55, 59], [57, 66], [53, 73]], hex("#E0F2FE"));
  fg.line(49, 61, 57, 74, hex("#FFFFFF"), 1);

  canvas.blitLayer(fg, ox, oy, hex("#0A1628"), 100, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 15, oy + 23, 3, hex("#FFFFFF"), hex("#7DD3FC"));
  canvas.sparkle(ox + 55, oy + 30, 2, hex("#FFFFFF"), hex("#BAE6FD"));
  canvas.sparkle(ox + 53, oy + 65, 3, hex("#FFFFFF"), hex("#E0F2FE"));
}

// (1,0) Sekien, Phoenix Flame — fiery plumage, crimson-gold armor, blazing phoenix wings
function drawJokerSekien(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#3B0A0A"), bgMid: hex("#7F1D1D"), bgBot: hex("#450A0A"),
    aura: hex("#F97316"), pip: hex("#F59E0B"), pipHi: hex("#FEF08A"),
    bezelHi: hex("#FEF3C7"), bezelMid: hex("#F3D9A4"), bezelLo: hex("#C2954E"),
    stars: 202,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Sweeping Phoenix Flame Wings behind shoulders
  fg.poly([[8, 42], [18, 24], [27, 48], [21, 66], [10, 58]], hex("#DC2626"));
  fg.poly([[11, 45], [18, 31], [24, 50], [17, 60]], hex("#F97316"));
  fg.poly([[14, 48], [18, 39], [21, 52]], hex("#FACC15"));
  fg.poly([[62, 42], [52, 24], [43, 48], [49, 66], [60, 58]], hex("#DC2626"));
  fg.poly([[59, 45], [52, 31], [46, 50], [53, 60]], hex("#F97316"));
  fg.poly([[56, 48], [52, 39], [49, 52]], hex("#FACC15"));

  drawHeroBustBase(fg, {
    longHair: false,
    robeDark: hex("#450A0A"), robeMid: hex("#991B1B"),
    trim: hex("#F59E0B"), gem: hex("#FEF08A"),
    hairDark: hex("#991B1B"), hairMid: hex("#EF4444"),
    skin: hex("#FDE5D2"), skinShadow: hex("#D9A88F"), skinHi: hex("#FFF3E8"),
    eye: hex("#FACC15"),
  });
  // Gilded phoenix pauldrons
  fg.poly([[14, 62], [23, 55], [27, 63], [16, 67]], hex("#D97706"));
  fg.poly([[56, 62], [47, 55], [43, 63], [54, 67]], hex("#D97706"));
  // Spiky crimson flame hair & golden phoenix brow crest
  fg.poly([[23, 35], [21, 22], [29, 24], [35, 15], [41, 24], [49, 22], [47, 35], [41, 30], [35, 33], [29, 30]], hex("#EF4444"));
  fg.poly([[28, 25], [35, 18], [42, 25], [35, 29]], hex("#F97316"));
  fg.diamond(35, 26, 3, hex("#FACC15"));
  // Blazing flame orb in chest/foreground
  fg.circle(35, 76, 9, hex("#EA580C"));
  fg.circle(35, 75, 6, hex("#FACC15"));
  fg.circle(35, 74, 3, hex("#FEF9C3"));

  canvas.blitLayer(fg, ox, oy, hex("#1D0808"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 15, oy + 19, 3, hex("#FEF08A"), hex("#F97316"));
  canvas.sparkle(ox + 56, oy + 20, 3, hex("#FEF08A"), hex("#F97316"));
}

// (2,0) Shadow, Rift Stalker — hooded violet-obsidian assassin, glowing eyes, twin rift daggers
function drawJokerShadow(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#110D2E"), bgMid: hex("#261B59"), bgBot: hex("#140F33"),
    aura: hex("#A855F7"), pip: hex("#A78BFA"), pipHi: hex("#F3E8FF"),
    bezelHi: hex("#EDE9FE"), bezelMid: hex("#C9BEEB"), bezelLo: hex("#8B7DB8"),
    stars: 303,
  });
  // Diagonal rift tear slash behind Shadow
  canvas.line(ox + 11, oy + 80, ox + 59, oy + 14, hex("#7C3AED"), 5);
  canvas.line(ox + 12, oy + 79, ox + 58, oy + 15, hex("#DDD6FE"), 2);

  const fg = new Canvas(CARD_W, CARD_H);
  // Dark cowl/hood & cloak with rim light fold
  fg.poly([[14, 88], [18, 52], [24, 24], [35, 16], [46, 24], [52, 52], [56, 88]], hex("#1E1B4B"));
  fg.poly([[18, 88], [22, 54], [27, 27], [35, 21], [43, 27], [48, 54], [52, 88]], hex("#312E81"));
  fg.line(25, 25, 35, 18, hex("#8B5CF6"), 1);
  fg.line(35, 18, 45, 25, hex("#A78BFA"), 1);
  // Shadowed interior hood cavity
  fg.ellipse(35, 38, 9, 11, hex("#0B081C"));
  // Glowing violet-white assassin eyes inside cowl
  fg.rect(29, 36, 4, 2, hex("#C084FC"));
  fg.rect(37, 36, 4, 2, hex("#C084FC"));
  fg.set(31, 36, hex("#FFFFFF"));
  fg.set(38, 36, hex("#FFFFFF"));
  // Scarf wrap across lower face
  fg.poly([[23, 45], [47, 45], [49, 55], [21, 55]], hex("#4C1D95"));
  fg.line(23, 48, 47, 48, hex("#8B5CF6"), 2);
  // Twin glowing rift daggers crossed in foreground
  fg.line(15, 62, 48, 82, hex("#A78BFA"), 3);
  fg.line(16, 62, 46, 80, hex("#FFFFFF"), 1);
  fg.line(55, 62, 22, 82, hex("#A78BFA"), 3);
  fg.line(54, 62, 24, 80, hex("#FFFFFF"), 1);
  fg.diamond(15, 62, 3, hex("#F59E0B"));
  fg.diamond(55, 62, 3, hex("#F59E0B"));

  canvas.blitLayer(fg, ox, oy, hex("#0B071A"), 110, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 54, oy + 20, 3, hex("#FFFFFF"), hex("#C084FC"));
  canvas.sparkle(ox + 16, oy + 76, 2, hex("#FFFFFF"), hex("#A78BFA"));
}

// (3,0) Aoiro, Briar Warden — emerald braided hair, briar flower crown, curling golden-thorn vines
function drawJokerAoiro(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#062616"), bgMid: hex("#114B2B"), bgBot: hex("#072C19"),
    aura: hex("#4ADE80"), pip: hex("#4ADE80"), pipHi: hex("#DCFCE7"),
    bezelHi: hex("#ECFDF5"), bezelMid: hex("#C6EBD5"), bezelLo: hex("#82B89A"),
    stars: 404,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  drawHeroBustBase(fg, {
    longHair: true,
    robeDark: hex("#0F3D24"), robeMid: hex("#166534"),
    trim: hex("#86EFAC"), gem: hex("#FACC15"),
    hairDark: hex("#14532D"), hairMid: hex("#16A34A"),
    skin: hex("#FDEEE2"), skinShadow: hex("#DFC2B0"), skinHi: hex("#FFF7F0"),
    eye: hex("#22C55E"),
  });
  // Verdant hair bangs & tapered twin shoulder braids
  fg.poly([[23, 35], [26, 22], [35, 19], [44, 22], [47, 35], [41, 29], [35, 34], [29, 29]], hex("#4ADE80"));
  fg.poly([[20, 44], [24, 44], [22, 66], [17, 61]], hex("#22C55E"));
  fg.poly([[46, 44], [50, 44], [53, 61], [48, 66]], hex("#22C55E"));
  // Crown of golden blossoms & emerald leaves
  fg.line(23, 25, 47, 25, hex("#166534"), 2);
  fg.diamond(25, 24, 3, hex("#FACC15"));
  fg.diamond(35, 21, 4, hex("#FEF08A"));
  fg.diamond(35, 21, 2, hex("#F59E0B"));
  fg.diamond(45, 24, 3, hex("#FACC15"));
  // Foreground coiling thorny vines with fuller leaves & golden thorns
  fg.line(12, 82, 26, 68, hex("#16A34A"), 3);
  fg.line(26, 68, 45, 74, hex("#22C55E"), 3);
  fg.line(45, 74, 58, 60, hex("#4ADE80"), 3);
  fg.diamond(18, 72, 5, hex("#4ADE80")); fg.diamond(18, 72, 2, hex("#DCFCE7"));
  fg.diamond(52, 68, 5, hex("#22C55E")); fg.diamond(52, 68, 2, hex("#BBF7D0"));
  fg.diamond(35, 71, 4, hex("#86EFAC"));
  fg.rect(24, 65, 2, 2, hex("#FACC15"));
  fg.rect(42, 76, 2, 2, hex("#FACC15"));
  fg.rect(56, 58, 2, 2, hex("#FEF08A"));

  canvas.blitLayer(fg, ox, oy, hex("#061E11"), 100, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 15, oy + 32, 2, hex("#FEF08A"), hex("#4ADE80"));
  canvas.sparkle(ox + 56, oy + 52, 3, hex("#FFFFFF"), hex("#86EFAC"));
}

// (4,0) Kaijin, Ash Alchemist — ash-grey hair, brass goggles, dual fire+frost alembic flask with vapor
function drawJokerKaijin(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#1F1A1C"), bgMid: hex("#3F2E36"), bgBot: hex("#1C1917"),
    aura: hex("#F59E0B"), pip: hex("#FB923C"), pipHi: hex("#FED7AA"),
    bezelHi: hex("#F5F0EB"), bezelMid: hex("#D6CBC2"), bezelLo: hex("#9C8F85"),
    stars: 505,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  drawHeroBustBase(fg, {
    longHair: false,
    robeDark: hex("#292524"), robeMid: hex("#57534E"),
    trim: hex("#D97706"), gem: hex("#38BDF8"),
    hairDark: hex("#78716C"), hairMid: hex("#D6D3D1"),
    skin: hex("#F5E2D0"), skinShadow: hex("#C9AA92"), skinHi: hex("#FFF2E6"),
    eye: hex("#F59E0B"),
  });
  // Ash hair & brass alchemist goggles perched on forehead
  fg.poly([[23, 34], [25, 21], [35, 18], [45, 21], [47, 34], [39, 30], [31, 30]], hex("#D6D3D1"));
  fg.rect(24, 24, 22, 5, hex("#92400E"));
  fg.circle(29, 26, 4, hex("#F59E0B"));
  fg.circle(29, 26, 2, hex("#38BDF8"));
  fg.circle(41, 26, 4, hex("#F59E0B"));
  fg.circle(41, 26, 2, hex("#F97316"));
  // Foreground glowing glass alembic flask with swirling dual Flame + Frost essence
  fg.rect(32, 58, 6, 7, hex("#CBD5E1"));
  fg.rect(31, 56, 8, 2, hex("#F59E0B"));
  fg.circle(35, 74, 12, hex("#94A3B8"));
  fg.circle(35, 74, 10, hex("#1E293B"));
  for (let py = 68; py <= 83; py++) {
    for (let px = 26; px <= 44; px++) {
      if ((px - 35) * (px - 35) + (py - 74) * (py - 74) <= 81) {
        fg.set(px, py, px < 35 ? (py < 75 ? hex("#F97316") : hex("#DC2626")) : (py < 75 ? hex("#7DD3FC") : hex("#0284C7")));
      }
    }
  }
  fg.line(29, 70, 31, 74, hex("#FFFFFF"), 1);

  canvas.blitLayer(fg, ox, oy, hex("#161214"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 53, 3, hex("#FEF08A"), hex("#F97316"));
  canvas.sparkle(ox + 51, oy + 69, 2, hex("#FFFFFF"), hex("#38BDF8"));
}

// (0,1) Glacial Bridge — perspective frost arch spanning icy canyon peaks
function drawJokerGlacialBridge(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#091933"), bgMid: hex("#134074"), bgBot: hex("#08223A"),
    aura: hex("#67E8F9"), pip: hex("#38BDF8"), pipHi: hex("#E0F2FE"),
    stars: 606,
  });
  // Aurora ribbon across sky
  canvas.line(ox + 9, oy + 22, ox + 36, oy + 15, hex("#34D399", 110), 4);
  canvas.line(ox + 32, oy + 16, ox + 61, oy + 26, hex("#38BDF8", 120), 4);

  const fg = new Canvas(CARD_W, CARD_H);
  // Left and right icy cliffs
  fg.poly([[6, 88], [6, 46], [19, 44], [24, 88]], hex("#0E3B5E"));
  fg.poly([[6, 46], [19, 44], [15, 58], [6, 56]], hex("#38BDF8"));
  fg.poly([[64, 88], [64, 46], [51, 44], [46, 88]], hex("#0E3B5E"));
  fg.poly([[64, 46], [51, 44], [55, 58], [64, 56]], hex("#38BDF8"));
  // Arched crystalline bridge span
  for (let x = 14; x <= 56; x++) {
    const t = (x - 35) / 21;
    const topY = Math.round(40 + t * t * 8);
    const botY = Math.round(52 + t * t * 14);
    for (let y = topY; y <= botY; y++) {
      const col = y <= topY + 2 ? hex("#F0F9FF") : (y <= topY + 5 ? hex("#7DD3FC") : hex("#0284C7"));
      fg.set(x, y, col);
    }
  }
  // Hanging icicles beneath arch
  for (const [ix, len] of [[24, 9], [31, 13], [35, 16], [40, 11], [47, 8]]) {
    fg.poly([[ix - 2, 53], [ix + 2, 53], [ix, 53 + len]], hex("#BAE6FD"));
  }
  // Glowing rune pillars at bridge posts
  fg.rect(14, 30, 5, 16, hex("#7DD3FC"));
  fg.rect(52, 30, 5, 16, hex("#7DD3FC"));
  fg.diamond(16, 28, 3, hex("#FFFFFF"));
  fg.diamond(54, 28, 3, hex("#FFFFFF"));

  canvas.blitLayer(fg, ox, oy, hex("#081B2E"), 95, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 32, 3, hex("#FFFFFF"), hex("#7DD3FC"));
}

// (1,1) Wildfire Engine — molten brass furnace core with gears & fire grate
function drawJokerWildfireEngine(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#2C0B06"), bgMid: hex("#5E170B"), bgBot: hex("#240A05"),
    aura: hex("#FB923C"), pip: hex("#F97316"), pipHi: hex("#FEF08A"),
    stars: 707,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Twin brass exhaust chimneys
  fg.rect(17, 17, 9, 20, hex("#92400E"));
  fg.rect(19, 17, 4, 20, hex("#D97706"));
  fg.rect(45, 17, 9, 20, hex("#92400E"));
  fg.rect(47, 17, 4, 20, hex("#D97706"));
  // Flame plumes from chimneys
  fg.diamond(21, 14, 5, hex("#EF4444"));
  fg.diamond(21, 14, 2, hex("#FACC15"));
  fg.diamond(49, 14, 5, hex("#EF4444"));
  fg.diamond(49, 14, 2, hex("#FACC15"));
  // Main brass boiler chassis
  fg.rect(13, 34, 45, 44, hex("#78350F"));
  fg.rect(16, 37, 39, 38, hex("#B45309"));
  fg.frame(15, 36, 41, 40, hex("#F59E0B"));
  // Roaring furnace core grate
  fg.circle(35, 56, 14, hex("#DC2626"));
  fg.circle(35, 56, 10, hex("#F97316"));
  fg.circle(35, 56, 6, hex("#FACC15"));
  fg.circle(35, 56, 3, hex("#FEF9C3"));
  // Iron grate bars
  for (const bx of [28, 35, 42]) fg.line(bx, 43, bx, 69, hex("#292524"), 2);
  fg.line(22, 56, 48, 56, hex("#292524"), 2);
  // Rivets & feet
  fg.rect(16, 78, 10, 6, hex("#44403C"));
  fg.rect(45, 78, 10, 6, hex("#44403C"));
  for (const [rx, ry] of [[18, 39], [51, 39], [18, 72], [51, 72]]) {
    fg.rect(rx, ry, 2, 2, hex("#FEF08A"));
  }

  canvas.blitLayer(fg, ox, oy, hex("#1A0804"), 100, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 25, 3, hex("#FEF08A"), hex("#F97316"));
}

// (2,1) Steam Vent — volcanic magma crack meets glacial frost, billowing white-cyan steam
function drawJokerSteamVent(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#11263B"), bgMid: hex("#264963"), bgBot: hex("#3B1612"),
    aura: hex("#E0F2FE"), pip: hex("#7DD3FC"), pipHi: hex("#FED7AA"),
    stars: 808,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Billowing layered steam cloud plumes rising to top
  fg.circle(35, 29, 15, hex("#BAE6FD"));
  fg.circle(24, 36, 11, hex("#E0F2FE"));
  fg.circle(46, 35, 11, hex("#CBD5E1"));
  fg.circle(35, 42, 12, hex("#F8FAFC"));
  fg.circle(32, 27, 8, hex("#FFFFFF"));
  fg.circle(42, 24, 6, hex("#F0F9FF"));
  // High-pressure vertical geyser jet
  fg.poly([[30, 66], [33, 38], [38, 38], [41, 66]], hex("#FFFFFF"));
  fg.poly([[32, 66], [34, 42], [37, 42], [39, 66]], hex("#7DD3FC"));
  // Left frost rock mound & right volcanic magma mound
  fg.poly([[8, 86], [10, 64], [28, 60], [32, 86]], hex("#0C4A6E"));
  fg.poly([[11, 65], [27, 61], [24, 72], [11, 70]], hex("#38BDF8"));
  fg.poly([[62, 86], [60, 64], [42, 60], [38, 86]], hex("#7F1D1D"));
  fg.poly([[59, 65], [43, 61], [46, 72], [59, 70]], hex("#F97316"));
  // Glowing orange-cyan fissure core at base
  fg.poly([[29, 86], [32, 62], [38, 62], [41, 86]], hex("#EA580C"));
  fg.poly([[32, 84], [34, 66], [37, 66], [38, 84]], hex("#FEF08A"));

  canvas.blitLayer(fg, ox, oy, hex("#0F172A"), 95, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 22, oy + 20, 2, hex("#FFFFFF"), hex("#7DD3FC"));
  canvas.sparkle(ox + 50, oy + 22, 2, hex("#FEF08A"), hex("#FB923C"));
}

// (3,1) Tectonic Wall — high-ground terraced stone-and-gold bastion tower
function drawJokerTectonicWall(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#1E1B18"), bgMid: hex("#3D352E"), bgBot: hex("#261E18"),
    aura: hex("#F59E0B"), pip: hex("#D97706"), pipHi: hex("#FEF3C7"),
    stars: 909,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // High-ground golden elevation chevron aura behind tower
  fg.line(18, 30, 35, 16, hex("#FACC15"), 3);
  fg.line(35, 16, 52, 30, hex("#FACC15"), 3);
  fg.line(23, 35, 35, 25, hex("#FEF08A"), 2);
  fg.line(35, 25, 47, 35, hex("#FEF08A"), 2);
  // Stepped stone fortress body
  fg.rect(14, 42, 43, 42, hex("#57534E"));
  fg.rect(17, 45, 37, 36, hex("#78716C"));
  // Battlement crenellations
  fg.rect(14, 34, 9, 10, hex("#A8A29E"));
  fg.rect(31, 31, 9, 13, hex("#D6D3D1"));
  fg.rect(48, 34, 9, 10, hex("#A8A29E"));
  // Stone brick mortar lines
  for (let y = 52; y <= 76; y += 8) fg.line(16, y, 54, y, hex("#44403C"), 1);
  // Gilded steel bastion shield emblem mounted on wall
  fg.poly([[25, 50], [45, 50], [45, 65], [35, 77], [25, 65]], hex("#92400E"));
  fg.poly([[27, 52], [43, 52], [43, 64], [35, 74], [27, 64]], hex("#F59E0B"));
  fg.line(35, 53, 35, 72, hex("#FEF3C7"), 2);
  fg.line(28, 61, 42, 61, hex("#FEF3C7"), 2);

  canvas.blitLayer(fg, ox, oy, hex("#171310"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 16, 3, hex("#FFFFFF"), hex("#FACC15"));
}

// (4,1) Rift Chasm — jagged dimensional tear devouring a fractured playing card
function drawJokerRiftChasm(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#0E0721"), bgMid: hex("#24124D"), bgBot: hex("#0B051A"),
    aura: hex("#C084FC"), pip: hex("#A855F7"), pipHi: hex("#F3E8FF"),
    stars: 1010,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Swirling cosmic vortex rings
  fg.ellipse(35, 48, 25, 29, hex("#581C87"), true, 3);
  fg.ellipse(35, 48, 19, 23, hex("#7E22CE"), true, 2);
  // Jagged vertical void chasm tear
  fg.poly([
    [35, 14], [43, 30], [39, 44], [46, 56], [35, 83],
    [24, 58], [31, 45], [27, 30],
  ], hex("#A855F7"));
  fg.poly([
    [35, 18], [40, 32], [37, 45], [42, 57], [35, 79],
    [28, 57], [33, 45], [30, 32],
  ], hex("#090414"));
  // Fractured mini playing card halves being pulled into the chasm
  fg.poly([[11, 36], [23, 31], [27, 47], [15, 52]], hex("#F8FAFC"));
  fg.diamond(19, 41, 3, hex("#EF4444"));
  fg.poly([[45, 52], [58, 48], [61, 64], [48, 68]], hex("#E2E8F0"));
  fg.diamond(53, 58, 3, hex("#1E293B"));
  // Crackling energy bolts
  fg.line(23, 40, 32, 44, hex("#E9D5FF"), 1);
  fg.line(38, 54, 47, 56, hex("#E9D5FF"), 1);

  canvas.blitLayer(fg, ox, oy, hex("#080312"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 48, 4, hex("#FFFFFF"), hex("#D8B4FE"));
}

// (0,2) Starlight Conduit — gilded crystal obelisk refracting starlight into 5 elemental beams
function drawJokerStarlightConduit(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#0A1026"), bgMid: hex("#172554"), bgBot: hex("#0F172A"),
    aura: hex("#FDE047"), pip: hex("#FBBF24"), pipHi: hex("#FFFFFF"),
    stars: 1111,
  });
  // Five refracted elemental rays radiating from prism crystal
  canvas.line(ox + 35, oy + 42, ox + 10, oy + 62, hex("#EF4444", 190), 2);
  canvas.line(ox + 35, oy + 42, ox + 13, oy + 78, hex("#38BDF8", 190), 2);
  canvas.line(ox + 35, oy + 42, ox + 35, oy + 84, hex("#FACC15", 190), 2);
  canvas.line(ox + 35, oy + 42, ox + 57, oy + 78, hex("#4ADE80", 190), 2);
  canvas.line(ox + 35, oy + 42, ox + 60, oy + 62, hex("#A855F7", 190), 2);

  const fg = new Canvas(CARD_W, CARD_H);
  // Incoming zenith starbeam
  fg.rect(33, 8, 5, 22, hex("#FEF08A"));
  fg.rect(35, 8, 1, 22, hex("#FFFFFF"));
  // Astrolabe gold halo rings around obelisk
  fg.circle(35, 42, 17, hex("#D97706"), true, 2);
  fg.ellipse(35, 42, 22, 8, hex("#FBBF24"), true, 1.5);
  // Central prism obelisk crystal
  fg.poly([[35, 22], [44, 42], [35, 68], [26, 42]], hex("#38BDF8"));
  fg.poly([[35, 22], [44, 42], [35, 68]], hex("#0284C7"));
  fg.poly([[35, 26], [39, 42], [35, 60], [31, 42]], hex("#E0F2FE"));
  // Pedestal base
  fg.poly([[23, 82], [28, 70], [42, 70], [47, 82]], hex("#92400E"));
  fg.rect(25, 74, 21, 3, hex("#F59E0B"));

  canvas.blitLayer(fg, ox, oy, hex("#0A0D1E"), 100, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 42, 5, hex("#FFFFFF"), hex("#FEF08A"));
}

// (1,2) Shattered Realms Tree (LEGENDARY) — gold-framed cosmic World Tree with 5 elemental fruits
function drawJokerTree(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#090C1C"), bgMid: hex("#1A1C3B"), bgBot: hex("#0B1124"),
    aura: hex("#F59E0B"), pip: hex("#F59E0B"), pipHi: hex("#FFFFFF"),
    bezelHi: hex("#FEF08A"), bezelMid: hex("#F59E0B"), bezelLo: hex("#B45309"),
    innerLine: hex("#FFFBEB"),
    stars: 1212,
  });
  // Celestial astrolabe rings behind the Tree
  canvas.circle(ox + 35, oy + 44, 24, hex("#D97706", 170), true, 1.5);
  canvas.ellipse(ox + 35, oy + 44, 26, 11, hex("#FDE047", 150), true, 1.3);

  const fg = new Canvas(CARD_W, CARD_H);
  // Spreading roots & luminous golden trunk
  fg.poly([[31, 78], [33, 46], [38, 46], [40, 78]], hex("#B45309"));
  fg.poly([[33, 76], [34, 46], [37, 46], [38, 76]], hex("#F59E0B"));
  fg.line(33, 72, 17, 83, hex("#D97706"), 3);
  fg.line(38, 72, 54, 83, hex("#D97706"), 3);
  fg.line(35, 74, 35, 84, hex("#FBBF24"), 2);
  // Crown foliage layers (lush deep sapphire-teal & golden rim highlights)
  fg.circle(35, 34, 17, hex("#0F3F52"));
  fg.circle(23, 39, 10, hex("#115E59"));
  fg.circle(47, 39, 10, hex("#115E59"));
  fg.circle(35, 29, 13, hex("#14B8A6"));
  fg.circle(35, 26, 8, hex("#5EEAD4"));
  // Golden branches visible inside canopy
  fg.line(35, 50, 23, 38, hex("#FBBF24"), 2);
  fg.line(35, 50, 47, 38, hex("#FBBF24"), 2);
  fg.line(35, 45, 27, 26, hex("#FEF08A"), 2);
  fg.line(35, 45, 43, 26, hex("#FEF08A"), 2);
  // 5 Glowing Elemental Star-Fruits on the Shattered Realms Tree!
  fg.diamond(21, 38, 4, hex("#EF4444")); fg.set(21, 38, hex("#FEF08A")); // Flame
  fg.diamond(49, 38, 4, hex("#38BDF8")); fg.set(49, 38, hex("#FFFFFF")); // Frost
  fg.diamond(27, 24, 4, hex("#4ADE80")); fg.set(27, 24, hex("#ECFDF5")); // Vine
  fg.diamond(43, 24, 4, hex("#A855F7")); fg.set(43, 24, hex("#F3E8FF")); // Rift
  fg.diamond(35, 33, 5, hex("#FACC15")); fg.diamond(35, 33, 2, hex("#FFFFFF")); // Core/Wall

  canvas.blitLayer(fg, ox, oy, hex("#0B0818"), 110, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 14, 4, hex("#FFFFFF"), hex("#FDE047"));
  canvas.sparkle(ox + 13, oy + 26, 2, hex("#FFFFFF"), hex("#7DD3FC"));
  canvas.sparkle(ox + 57, oy + 26, 2, hex("#FFFFFF"), hex("#F97316"));
}

// (2,2) Briar Snare — thorny circular vine lattice ensnaring a glowing amber rune core
function drawJokerBriarSnare(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#072213"), bgMid: hex("#134227"), bgBot: hex("#061E11"),
    aura: hex("#86EFAC"), pip: hex("#22C55E"), pipHi: hex("#FEF08A"),
    stars: 1313,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Outer and inner coiled briar loops
  fg.circle(35, 48, 22, hex("#15803D"), true, 4);
  fg.circle(35, 48, 20, hex("#22C55E"), true, 2);
  fg.circle(35, 48, 13, hex("#166534"), true, 3);
  fg.circle(35, 48, 12, hex("#4ADE80"), true, 1.5);
  // Crossed snare tendrils
  fg.line(15, 29, 55, 67, hex("#22C55E"), 3);
  fg.line(55, 29, 15, 67, hex("#4ADE80"), 3);
  // Sharp golden thorns around snare ring
  const thorns = [[35, 23], [57, 48], [35, 73], [13, 48], [20, 32], [50, 32], [20, 64], [50, 64]];
  for (const [tx, ty] of thorns) {
    fg.diamond(tx, ty, 3, hex("#FACC15"));
    fg.set(tx, ty, hex("#FEF9C3"));
  }
  // Trapped amber rune heart
  fg.diamond(35, 48, 8, hex("#D97706"));
  fg.diamond(35, 48, 5, hex("#FACC15"));
  fg.diamond(35, 48, 2, hex("#FFFFFF"));

  canvas.blitLayer(fg, ox, oy, hex("#051A0E"), 100, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 35, oy + 48, 3, hex("#FFFFFF"), hex("#FEF08A"));
}

// (3,2) Eclipse Catalyst — dark solar eclipse with blazing gold/violet diamond-ring corona
function drawJokerEclipseCatalyst(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#0F0720"), bgMid: hex("#2B124C"), bgBot: hex("#1A0A2E"),
    aura: hex("#F59E0B"), pip: hex("#F59E0B"), pipHi: hex("#E9D5FF"),
    stars: 1414,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Outer blazing violet & molten gold corona flares
  fg.circle(35, 47, 23, hex("#7C3AED"));
  fg.circle(35, 47, 20, hex("#D97706"));
  fg.circle(35, 47, 17, hex("#FACC15"));
  // Solar flare tongues
  fg.diamond(35, 22, 6, hex("#F59E0B"));
  fg.diamond(35, 72, 6, hex("#A855F7"));
  fg.diamond(11, 47, 6, hex("#F97316"));
  fg.diamond(59, 47, 6, hex("#C084FC"));
  // Pitch-black eclipsing moon disc
  fg.circle(35, 47, 14, hex("#090514"));
  // Inner crescent rim highlight
  fg.circle(35, 47, 14, hex("#FEF08A"), true, 1.5);
  // Diamond-ring flare on upper-right rim
  fg.circle(45, 37, 4, hex("#FFFFFF"));

  canvas.blitLayer(fg, ox, oy, hex("#080312"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 45, oy + 37, 6, hex("#FFFFFF"), hex("#FEF08A"));
}

// (4,2) Astral Forge — celestial anvil struck by starlight hammer showering sparks
function drawJokerAstralForge(canvas, ox, oy) {
  drawJokerCardBase(canvas, ox, oy, {
    bgTop: hex("#12152E"), bgMid: hex("#2A214A"), bgBot: hex("#2E1418"),
    aura: hex("#F97316"), pip: hex("#F59E0B"), pipHi: hex("#BAE6FD"),
    stars: 1515,
  });
  const fg = new Canvas(CARD_W, CARD_H);
  // Star-forged glowing blade resting on anvil
  fg.poly([[17, 50], [49, 48], [56, 51], [49, 54], [17, 53]], hex("#BAE6FD"));
  fg.line(20, 51, 52, 51, hex("#FFFFFF"), 1);
  // Celestial iron-and-gold anvil
  fg.poly([[11, 54], [58, 54], [51, 63], [19, 63]], hex("#475569"));
  fg.rect(14, 54, 42, 4, hex("#94A3B8"));
  fg.poly([[24, 63], [46, 63], [43, 73], [27, 73]], hex("#334155"));
  fg.poly([[16, 73], [54, 73], [58, 82], [12, 82]], hex("#475569"));
  fg.line(18, 76, 52, 76, hex("#F59E0B"), 2);
  // Raised celestial hammer mid-strike
  fg.line(20, 20, 44, 42, hex("#B45309"), 3);
  fg.poly([[34, 18], [50, 28], [44, 38], [28, 28]], hex("#CBD5E1"));
  fg.poly([[36, 20], [48, 28], [45, 33], [33, 25]], hex("#F59E0B"));
  // Shower of golden-cyan forge sparks
  for (const [sx, sy, col] of [[24, 43, "#FEF08A"], [31, 38, "#F97316"], [48, 41, "#7DD3FC"], [54, 45, "#FEF08A"], [19, 46, "#FACC15"]]) {
    fg.rect(sx, sy, 2, 2, hex(col));
  }

  canvas.blitLayer(fg, ox, oy, hex("#0F0C1D"), 105, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 36, oy + 49, 4, hex("#FFFFFF"), hex("#FACC15"));
}

// =========================================================================
// 5 ELEMENTAL REALM DECK BACKS (5x1 grid in sr_decks.png)
// =========================================================================

function drawDeckFrame(canvas, ox, oy, bgOuter, bgInner, trim, hi, patternFn) {
  const ink = hex("#12101B");
  for (let y = 0; y < CARD_H; y++) {
    for (let x = 0; x < CARD_W; x++) {
      if (isCardCornerCut(x, y)) continue;
      const d = Math.min(x, y, CARD_W - 1 - x, CARD_H - 1 - y);
      const isCornerEdge = (Math.min(x, CARD_W - 1 - x) + Math.min(y, CARD_H - 1 - y) === 3);
      if (d === 0 || isCornerEdge) canvas.set(ox + x, oy + y, ink);
      else if (d <= 2) canvas.set(ox + x, oy + y, d === 1 ? hi : trim);
      else if (d <= 4) canvas.set(ox + x, oy + y, bgOuter);
      else if (d === 5) canvas.set(ox + x, oy + y, trim);
      else {
        const thresh = (BAYER4[y & 3][x & 3] + 0.5) / 16;
        const dist = Math.hypot((x - 35) / 30, (y - 47) / 42);
        canvas.set(ox + x, oy + y, dist > thresh ? bgOuter : bgInner);
      }
    }
  }
  // Symmetrical corner flourishes
  for (const [cx, cy] of [[11, 11], [CARD_W - 12, 11], [11, CARD_H - 12], [CARD_W - 12, CARD_H - 12]]) {
    canvas.diamond(ox + cx, oy + cy, 3, trim);
    canvas.set(ox + cx, oy + cy, hi);
  }
  patternFn();
}

function drawDeckAstrolabe(canvas, ox, oy) {
  drawDeckFrame(canvas, ox, oy, hex("#0B162C"), hex("#1D3557"), hex("#D97706"), hex("#FEF08A"), () => {
    const fg = new Canvas(CARD_W, CARD_H);
    const cx = 35, cy = 47;
    fg.circle(cx, cy, 22, hex("#D97706"), true, 2);
    fg.circle(cx, cy, 16, hex("#FBBF24"), true, 1.5);
    fg.ellipse(cx, cy, 23, 9, hex("#38BDF8"), true, 1.3);
    fg.ellipse(cx, cy, 9, 23, hex("#F59E0B"), true, 1.3);
    fg.line(cx, cy - 28, cx, cy + 28, hex("#FEF08A"), 1);
    fg.line(cx - 24, cy, cx + 24, cy, hex("#FEF08A"), 1);
    fg.diamond(cx, cy, 7, hex("#F59E0B"));
    fg.diamond(cx, cy, 4, hex("#FFFFFF"));
    canvas.blitLayer(fg, ox, oy, hex("#081020"), 80, ART_CLIP(ox, oy));
  });
}

function drawDeckGlacialMirror(canvas, ox, oy) {
  drawDeckFrame(canvas, ox, oy, hex("#07223B"), hex("#0E4B78"), hex("#38BDF8"), hex("#F0F9FF"), () => {
    const fg = new Canvas(CARD_W, CARD_H);
    const cx = 35, cy = 47;
    // Symmetrical mirrored ice facets
    fg.diamond(cx, cy, 22, hex("#0284C7"));
    fg.diamond(cx, cy, 16, hex("#7DD3FC"));
    fg.diamond(cx, cy, 10, hex("#E0F2FE"));
    fg.diamond(cx, cy, 4, hex("#FFFFFF"));
    fg.line(cx, cy - 29, cx, cy + 29, hex("#FFFFFF"), 2);
    fg.line(cx - 22, cy, cx + 22, cy, hex("#FFFFFF"), 2);
    fg.line(cx - 16, cy - 16, cx + 16, cy + 16, hex("#BAE6FD"), 1);
    fg.line(cx - 16, cy + 16, cx + 16, cy - 16, hex("#BAE6FD"), 1);
    fg.diamond(cx, 18, 4, hex("#7DD3FC"));
    fg.diamond(cx, 76, 4, hex("#7DD3FC"));
    canvas.blitLayer(fg, ox, oy, hex("#05192B"), 85, ART_CLIP(ox, oy));
  });
}

function drawDeckWildfireForge(canvas, ox, oy) {
  drawDeckFrame(canvas, ox, oy, hex("#330B0A"), hex("#7C1D12"), hex("#F59E0B"), hex("#FEF08A"), () => {
    const fg = new Canvas(CARD_W, CARD_H);
    const cx = 35, cy = 47;
    // Forged diamond phoenix crest
    fg.poly([[cx, 18], [55, 47], [cx, 76], [15, 47]], hex("#B91C1C"));
    fg.poly([[cx, 24], [49, 47], [cx, 70], [21, 47]], hex("#EA580C"));
    fg.poly([[cx, 31], [43, 47], [cx, 63], [27, 47]], hex("#FACC15"));
    fg.diamond(cx, cy, 6, hex("#FEF9C3"));
    // Forged corner chains
    fg.line(18, 22, 52, 22, hex("#F59E0B"), 2);
    fg.line(18, 72, 52, 72, hex("#F59E0B"), 2);
    canvas.blitLayer(fg, ox, oy, hex("#1C0605"), 90, ART_CLIP(ox, oy));
  });
}

function drawDeckRiftChasm(canvas, ox, oy) {
  drawDeckFrame(canvas, ox, oy, hex("#12092B"), hex("#32186E"), hex("#A855F7"), hex("#F3E8FF"), () => {
    const fg = new Canvas(CARD_W, CARD_H);
    const cx = 35, cy = 47;
    fg.circle(cx, cy, 22, hex("#6D28D9"), true, 3);
    fg.circle(cx, cy, 15, hex("#A78BFA"), true, 2);
    // Symmetrical hourglass rift tear
    fg.poly([[23, 21], [47, 21], [37, 47], [47, 73], [23, 73], [33, 47]], hex("#C084FC"));
    fg.poly([[27, 24], [43, 24], [36, 47], [43, 70], [27, 70], [34, 47]], hex("#0B061A"));
    fg.diamond(cx, cy, 5, hex("#FFFFFF"));
    canvas.blitLayer(fg, ox, oy, hex("#0A0419"), 90, ART_CLIP(ox, oy));
  });
}

function drawDeckTree(canvas, ox, oy) {
  drawDeckFrame(canvas, ox, oy, hex("#0A1224"), hex("#192B4D"), hex("#F59E0B"), hex("#FEF08A"), () => {
    const fg = new Canvas(CARD_W, CARD_H);
    const cx = 35, cy = 47;
    // Symmetrical filigree Shattered Realms Tree crest
    fg.circle(cx, cy, 23, hex("#D97706"), true, 2);
    fg.line(cx, 24, cx, 71, hex("#F59E0B"), 3);
    fg.line(cx, 48, 22, 34, hex("#FBBF24"), 2);
    fg.line(cx, 48, 48, 34, hex("#FBBF24"), 2);
    fg.line(cx, 57, 23, 68, hex("#D97706"), 2);
    fg.line(cx, 57, 47, 68, hex("#D97706"), 2);
    fg.diamond(22, 34, 4, hex("#EF4444"));
    fg.diamond(48, 34, 4, hex("#38BDF8"));
    fg.diamond(23, 67, 4, hex("#4ADE80"));
    fg.diamond(47, 67, 4, hex("#A855F7"));
    fg.diamond(cx, 24, 5, hex("#FEF08A"));
    fg.diamond(cx, 47, 4, hex("#FFFFFF"));
    canvas.blitLayer(fg, ox, oy, hex("#070B18"), 90, ART_CLIP(ox, oy));
  });
}

// =========================================================================
// 6 ASTRAL TERRAIN CONSUMABLES (6x1 grid in sr_consumables.png)
// =========================================================================

function drawAstralBase(canvas, ox, oy, bgTop, bgBot, accent, accentHi, seed) {
  const ink = hex("#0F0C1E");
  const gold = hex("#EAB308");
  const goldDark = hex("#92400E");
  for (let y = 0; y < CARD_H; y++) {
    for (let x = 0; x < CARD_W; x++) {
      if (isCardCornerCut(x, y)) continue;
      const d = Math.min(x, y, CARD_W - 1 - x, CARD_H - 1 - y);
      const isCornerEdge = (Math.min(x, CARD_W - 1 - x) + Math.min(y, CARD_H - 1 - y) === 3);
      if (d === 0 || isCornerEdge) canvas.set(ox + x, oy + y, ink);
      else if (d === 1 || d === 2) canvas.set(ox + x, oy + y, d === 1 ? hex("#1E1B4B") : gold);
      else if (d === 3) canvas.set(ox + x, oy + y, goldDark);
      else {
        const t = (y - 4) / (CARD_H - 9);
        const thresh = (BAYER4[y & 3][x & 3] + 0.5) / 16;
        canvas.set(ox + x, oy + y, t > thresh ? bgBot : bgTop);
      }
    }
  }
  // Tarot/Astral arched celestial niche frame inside card (upper semicircle + vertical pillars + base)
  for (let py = 8; py <= 32; py++) {
    for (let px = 10; px <= 60; px++) {
      const dist = Math.hypot(px - 35, py - 32);
      if (dist <= 24.7 && dist >= 23.1) {
        canvas.set(ox + px, oy + py, accent);
      }
    }
  }
  canvas.rect(ox + 10, oy + 32, 2, 48, accent);
  canvas.rect(ox + 59, oy + 32, 2, 48, accent);
  canvas.line(ox + 10, oy + 80, ox + 60, oy + 80, accent, 2);
  // Top crescent star emblem & subtle corner dots
  canvas.diamond(ox + 35, oy + 12, 3, accentHi);
  canvas.set(ox + 14, oy + 76, accentHi);
  canvas.set(ox + 56, oy + 76, accentHi);
  const rng = makeRng(seed);
  for (let i = 0; i < 12; i++) {
    canvas.set(ox + 8 + Math.floor(rng() * 55), oy + 10 + Math.floor(rng() * 68), hex("#FFFFFF", 160));
  }
}

function drawConsFrostSeal(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#082442"), hex("#061326"), hex("#38BDF8"), hex("#E0F2FE"), 2101);
  const fg = new Canvas(CARD_W, CARD_H);
  // Wax ribbon tails beneath seal
  fg.poly([[23, 58], [32, 58], [26, 81], [19, 75]], hex("#0284C7"));
  fg.poly([[38, 58], [47, 58], [51, 75], [44, 81]], hex("#0369A1"));
  // Scalloped icy wax seal disc
  fg.circle(35, 46, 17, hex("#0284C7"));
  fg.circle(35, 46, 14, hex("#38BDF8"));
  fg.circle(35, 46, 11, hex("#0C4A6E"));
  // Crisp snowflake rune stamped in center
  fg.line(35, 36, 35, 56, hex("#F0F9FF"), 2);
  fg.line(25, 46, 45, 46, hex("#F0F9FF"), 2);
  fg.line(28, 39, 42, 53, hex("#BAE6FD"), 1);
  fg.line(28, 53, 42, 39, hex("#BAE6FD"), 1);
  fg.diamond(35, 46, 3, hex("#FFFFFF"));
  canvas.blitLayer(fg, ox, oy, hex("#061426"), 95, ART_CLIP(ox, oy));
}

function drawConsWildfireScroll(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#3A0D0E"), hex("#1C0607"), hex("#F97316"), hex("#FEF08A"), 2102);
  const fg = new Canvas(CARD_W, CARD_H);
  // Unrolled parchment scroll with wooden rollers
  fg.rect(17, 25, 37, 46, hex("#FDE68A"));
  fg.rect(20, 28, 31, 40, hex("#FEF3C7"));
  fg.rect(13, 22, 45, 6, hex("#92400E"));
  fg.rect(13, 68, 45, 6, hex("#92400E"));
  fg.rect(11, 23, 3, 4, hex("#F59E0B"));
  fg.rect(57, 23, 3, 4, hex("#F59E0B"));
  fg.rect(11, 69, 3, 4, hex("#F59E0B"));
  fg.rect(57, 69, 3, 4, hex("#F59E0B"));
  // Blazing flame glyph etched on parchment
  fg.circle(35, 52, 10, hex("#DC2626"));
  fg.diamond(35, 44, 9, hex("#F97316"));
  fg.diamond(35, 48, 5, hex("#FACC15"));
  fg.diamond(35, 51, 2, hex("#FFFFFF"));
  canvas.blitLayer(fg, ox, oy, hex("#1A0505"), 95, ART_CLIP(ox, oy));
}

function drawConsRiftShift(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#1A0C3B"), hex("#0C061F"), hex("#A855F7"), hex("#F3E8FF"), 2103);
  const fg = new Canvas(CARD_W, CARD_H);
  // Two opposing violet portal mirrors with phasing card between them
  fg.ellipse(20, 48, 6, 20, hex("#7C3AED"));
  fg.ellipse(20, 48, 3, 16, hex("#DDD6FE"));
  fg.ellipse(50, 48, 6, 20, hex("#7C3AED"));
  fg.ellipse(50, 48, 3, 16, hex("#DDD6FE"));
  // Phasing playing card splitting in mid-air
  fg.rect(26, 34, 19, 28, hex("#F8FAFC"));
  fg.rect(28, 36, 15, 24, hex("#E2E8F0"));
  fg.diamond(35, 48, 5, hex("#7C3AED"));
  // Diagonal phase split crack
  fg.line(23, 56, 47, 38, hex("#C084FC"), 2);
  fg.line(24, 55, 46, 39, hex("#FFFFFF"), 1);
  canvas.blitLayer(fg, ox, oy, hex("#090417"), 95, ART_CLIP(ox, oy));
}

function drawConsBriarBind(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#082917"), hex("#05170D"), hex("#4ADE80"), hex("#FEF08A"), 2104);
  const fg = new Canvas(CARD_W, CARD_H);
  // Carved grey-stone monolith tablet
  fg.poly([[23, 24], [47, 24], [51, 72], [19, 72]], hex("#64748B"));
  fg.poly([[26, 27], [44, 27], [47, 69], [23, 69]], hex("#94A3B8"));
  // Wrapping glowing emerald briar vines & yellow thorns
  fg.line(18, 36, 52, 44, hex("#16A34A"), 4);
  fg.line(52, 48, 18, 58, hex("#22C55E"), 4);
  fg.line(20, 62, 50, 69, hex("#4ADE80"), 3);
  fg.diamond(25, 38, 3, hex("#FACC15"));
  fg.diamond(45, 51, 3, hex("#FACC15"));
  fg.diamond(35, 65, 3, hex("#FEF08A"));
  fg.diamond(35, 33, 4, hex("#86EFAC"));
  canvas.blitLayer(fg, ox, oy, hex("#05170D"), 95, ART_CLIP(ox, oy));
}

function drawConsStormCall(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#0E1D3B"), hex("#261229"), hex("#FBBF24"), hex("#BAE6FD"), 2105);
  const fg = new Canvas(CARD_W, CARD_H);
  // Dual fire-and-frost cyclone rings
  fg.circle(35, 48, 20, hex("#38BDF8"), true, 3);
  fg.circle(35, 48, 14, hex("#F97316"), true, 3);
  // Jagged golden lightning bolt plunging through center
  fg.poly([[39, 20], [25, 47], [35, 47], [29, 76], [47, 44], [37, 44]], hex("#FACC15"));
  fg.poly([[38, 25], [29, 46], [36, 46], [32, 70], [43, 46], [36, 46]], hex("#FEF9C3"));
  canvas.blitLayer(fg, ox, oy, hex("#0A0D1E"), 95, ART_CLIP(ox, oy));
  canvas.sparkle(ox + 21, oy + 30, 3, hex("#FFFFFF"), hex("#7DD3FC"));
  canvas.sparkle(ox + 49, oy + 64, 3, hex("#FEF08A"), hex("#F97316"));
}

function drawConsWorldTreeSeed(canvas, ox, oy) {
  drawAstralBase(canvas, ox, oy, hex("#0F172A"), hex("#1E1B4B"), hex("#F59E0B"), hex("#FFFFFF"), 2106);
  const fg = new Canvas(CARD_W, CARD_H);
  // Luminous golden aura behind seed
  fg.circle(35, 48, 18, hex("#B45309", 180));
  fg.circle(35, 48, 13, hex("#F59E0B", 200));
  // Radiant World Tree Seed (teardrop acorn with gilded cap & sprouting star leaf)
  fg.ellipse(35, 52, 10, 13, hex("#FACC15"));
  fg.ellipse(33, 50, 5, 8, hex("#FEF9C3"));
  fg.poly([[24, 43], [35, 36], [46, 43], [43, 47], [27, 47]], hex("#92400E"));
  fg.line(26, 43, 44, 43, hex("#F59E0B"), 2);
  // Sprouting emerald-gold shoot on top
  fg.line(35, 36, 35, 25, hex("#4ADE80"), 2);
  fg.diamond(30, 29, 3, hex("#86EFAC"));
  fg.diamond(40, 29, 3, hex("#4ADE80"));
  // 5 orbiting elemental sparks
  fg.diamond(17, 48, 3, hex("#EF4444"));
  fg.diamond(53, 48, 3, hex("#38BDF8"));
  fg.diamond(22, 68, 3, hex("#4ADE80"));
  fg.diamond(48, 68, 3, hex("#A855F7"));
  fg.diamond(35, 20, 3, hex("#FFFFFF"));
  canvas.blitLayer(fg, ox, oy, hex("#090B1A"), 95, ART_CLIP(ox, oy));
}

// =========================================================================
// 4 ELEMENTAL VOUCHERS (4x1 grid in sr_vouchers.png, perforated ticket shape)
// =========================================================================

function drawVoucherBase(canvas, ox, oy, ticketMain, ticketDark, stripe, accent) {
  const ink = hex("#14111D");
  for (let y = 5; y < CARD_H - 5; y++) {
    for (let x = 4; x < CARD_W - 4; x++) {
      // Semicircular Balatro ticket notches on left & right middle + small corner cuts
      const dLeftNotch = Math.hypot(x - 4, y - 47);
      const dRightNotch = Math.hypot(x - (CARD_W - 5), y - 47);
      if (dLeftNotch < 5.2 || dRightNotch < 5.2) continue;
      if ((x === 4 || x === CARD_W - 5) && (y === 5 || y === CARD_H - 6)) continue;

      const onEdge =
        x === 4 || x === CARD_W - 5 || y === 5 || y === CARD_H - 6 ||
        dLeftNotch < 6.4 || dRightNotch < 6.4;
      if (onEdge) {
        canvas.set(ox + x, oy + y, ink);
      } else if (x === 5 || x === CARD_W - 6 || y === 6 || y === CARD_H - 7) {
        canvas.set(ox + x, oy + y, accent);
      } else if (y >= 72) {
        // Stub strip at bottom of voucher ticket
        canvas.set(ox + x, oy + y, (x % 4 < 2) ? ticketDark : stripe);
      } else {
        const thresh = (BAYER4[y & 3][x & 3] + 0.5) / 16;
        const t = (y - 7) / 64;
        canvas.set(ox + x, oy + y, t > thresh ? ticketDark : ticketMain);
      }
    }
  }
  // Perforated tear line above bottom stub
  for (let x = 8; x < CARD_W - 8; x += 4) {
    canvas.rect(ox + x, oy + 71, 2, 1, ink);
  }
  // Gold stub emblem dots
  canvas.diamond(ox + 35, oy + 80, 4, accent);
  canvas.diamond(ox + 20, oy + 80, 2, accent);
  canvas.diamond(ox + 50, oy + 80, 2, accent);
}

function drawVoucherAstrolabeLens(canvas, ox, oy) {
  drawVoucherBase(canvas, ox, oy, hex("#1D3557"), hex("#0F1E36"), hex("#2B4C7E"), hex("#F59E0B"));
  const fg = new Canvas(CARD_W, CARD_H);
  // Brass handle
  fg.line(45, 50, 56, 62, hex("#B45309"), 5);
  fg.line(45, 50, 55, 61, hex("#F59E0B"), 2);
  // Ornate astrolabe lens ring & cyan crystal glass
  fg.circle(33, 38, 17, hex("#D97706"));
  fg.circle(33, 38, 14, hex("#FBBF24"));
  fg.circle(33, 38, 11, hex("#0284C7"));
  fg.circle(33, 38, 8, hex("#7DD3FC"));
  fg.line(27, 32, 31, 36, hex("#FFFFFF"), 2);
  fg.diamond(33, 38, 3, hex("#FEF08A"));
  canvas.blitLayer(fg, ox, oy, hex("#0B1324"), 90, ART_CLIP(ox, oy));
}

function drawVoucherObservatory(canvas, ox, oy) {
  drawVoucherBase(canvas, ox, oy, hex("#1B1447"), hex("#0D0926"), hex("#31247A"), hex("#FDE047"));
  const fg = new Canvas(CARD_W, CARD_H);
  // Gilded dome observatory & brass telescope
  fg.circle(33, 44, 15, hex("#3B82F6"));
  fg.circle(33, 44, 12, hex("#60A5FA"));
  fg.rect(16, 44, 34, 21, hex("#1E293B"));
  fg.rect(19, 46, 28, 17, hex("#475569"));
  fg.line(16, 44, 50, 44, hex("#F59E0B"), 2);
  // Telescope barrel protruding up-right
  fg.line(34, 36, 54, 19, hex("#F59E0B"), 5);
  fg.line(35, 35, 53, 20, hex("#FEF08A"), 2);
  // Constellation stars
  fg.sparkle(56, 16, 3, hex("#FFFFFF"), hex("#FDE047"));
  fg.rect(19, 20, 2, 2, hex("#FFFFFF"));
  canvas.blitLayer(fg, ox, oy, hex("#0A061C"), 90, ART_CLIP(ox, oy));
}

function drawVoucherCrucible(canvas, ox, oy) {
  drawVoucherBase(canvas, ox, oy, hex("#4D140E"), hex("#2B0A07"), hex("#7C2D12"), hex("#FB923C"));
  const fg = new Canvas(CARD_W, CARD_H);
  // Rising molten flame & frost vapor above crucible
  fg.diamond(35, 24, 9, hex("#F97316"));
  fg.diamond(29, 28, 6, hex("#38BDF8"));
  fg.diamond(41, 28, 6, hex("#4ADE80"));
  fg.diamond(35, 26, 4, hex("#FEF08A"));
  // Heavy iron-and-gold alchemical cauldron
  fg.ellipse(35, 48, 18, 14, hex("#334155"));
  fg.ellipse(35, 46, 15, 11, hex("#475569"));
  fg.rect(19, 34, 32, 5, hex("#F59E0B"));
  fg.line(23, 35, 47, 35, hex("#FEF08A"), 2);
  // Feet & glowing band
  fg.rect(22, 60, 5, 5, hex("#1E293B"));
  fg.rect(43, 60, 5, 5, hex("#1E293B"));
  fg.diamond(35, 49, 5, hex("#F97316"));
  canvas.blitLayer(fg, ox, oy, hex("#170504"), 90, ART_CLIP(ox, oy));
}

function drawVoucherCatalystNexus(canvas, ox, oy) {
  drawVoucherBase(canvas, ox, oy, hex("#2E1065"), hex("#170838"), hex("#581C87"), hex("#FACC15"));
  const fg = new Canvas(CARD_W, CARD_H);
  // Five-node elemental star nexus connected by golden energy filaments
  const pts = [
    [35, 18, "#EF4444"],
    [53, 33, "#38BDF8"],
    [47, 56, "#4ADE80"],
    [23, 56, "#A855F7"],
    [17, 33, "#F59E0B"],
  ];
  for (let i = 0; i < pts.length; i++) {
    const a = pts[i];
    const b = pts[(i + 2) % pts.length];
    fg.line(a[0], a[1], b[0], b[1], hex("#FACC15"), 2);
  }
  fg.circle(35, 40, 8, hex("#FFFFFF"));
  fg.circle(35, 40, 5, hex("#F59E0B"));
  for (const [px, py, col] of pts) {
    fg.diamond(px, py, 5, hex(col));
    fg.set(px, py, hex("#FFFFFF"));
  }
  canvas.blitLayer(fg, ox, oy, hex("#0F0424"), 90, ART_CLIP(ox, oy));
}

// =========================================================================
// 3 ANIMATED BOSS BLINDS (21 frames x 3 rows of 34x34 in sr_blinds.png)
// =========================================================================

function drawBlindChip(canvas, ox, oy, frameIdx, cfg) {
  const cx = 17, cy = 17;
  const phase = (frameIdx / BLIND_FRAMES) * Math.PI * 2;
  const layer = new Canvas(BLIND_SIZE, BLIND_SIZE);

  // Outer beveled poker-chip circle (r = 15)
  layer.circle(cx, cy, 15, cfg.rimDark);
  layer.circle(cx, cy, 14, cfg.rimMid);
  // 8 rotating poker-chip edge notches
  for (let i = 0; i < 8; i++) {
    const a = phase / 2 + (i * Math.PI) / 4;
    const nx = Math.round(cx + Math.cos(a) * 13);
    const ny = Math.round(cy + Math.sin(a) * 13);
    layer.rect(nx - 1, ny - 1, 2, 2, cfg.notch);
  }
  // Inner recessed chip medallion
  layer.circle(cx, cy, 11, cfg.faceDark);
  layer.circle(cx, cy, 10, cfg.faceMid);

  cfg.drawEmblem(layer, cx, cy, phase, frameIdx);
  canvas.blitLayer(layer, ox, oy, hex("#0B0A12"), 0, { x: ox, y: oy, w: BLIND_SIZE, h: BLIND_SIZE });
}

function buildBlindsAtlas() {
  const spec = ATLAS_SPECS.sr_blinds;
  const atlas = new Canvas(spec.cols * spec.cellW, spec.rows * spec.cellH);

  // Row 0: Star Colossus (Gold & Obsidian pulsing celestial star-eye)
  for (let f = 0; f < BLIND_FRAMES; f++) {
    drawBlindChip(atlas, f * BLIND_SIZE, 0 * BLIND_SIZE, f, {
      rimDark: hex("#92400E"), rimMid: hex("#F59E0B"), notch: hex("#FEF08A"),
      faceDark: hex("#1E1B4B"), faceMid: hex("#312E81"),
      drawEmblem(layer, cx, cy, phase) {
        const pulse = Math.round(Math.sin(phase) * 1.5);
        // Rotating 4-point star crown
        for (let k = 0; k < 4; k++) {
          const a = phase + (k * Math.PI) / 2;
          layer.line(cx, cy, Math.round(cx + Math.cos(a) * (8 + pulse)), Math.round(cy + Math.sin(a) * (8 + pulse)), hex("#FACC15"), 2);
        }
        layer.diamond(cx, cy, 6, hex("#F59E0B"));
        layer.circle(cx, cy, 4, hex("#0F172A"));
        layer.rect(cx - 1, cy - 2, 2, 4, hex("#FEF08A"));
        layer.set(cx, cy, hex("#FFFFFF"));
      },
    });
  }

  // Row 1: Permafrost Sovereign (Cyan & Sapphire spinning 6-point frozen crown)
  for (let f = 0; f < BLIND_FRAMES; f++) {
    drawBlindChip(atlas, f * BLIND_SIZE, 1 * BLIND_SIZE, f, {
      rimDark: hex("#075985"), rimMid: hex("#38BDF8"), notch: hex("#F0F9FF"),
      faceDark: hex("#082F49"), faceMid: hex("#0C4A6E"),
      drawEmblem(layer, cx, cy, phase) {
        for (let k = 0; k < 6; k++) {
          const a = phase + (k * Math.PI) / 3;
          layer.line(cx, cy, Math.round(cx + Math.cos(a) * 8), Math.round(cy + Math.sin(a) * 8), hex("#BAE6FD"), 1);
        }
        // Sovereign ice crown silhouette
        layer.poly([[cx - 6, cy + 4], [cx - 7, cy - 3], [cx - 3, cy], [cx, cy - 6], [cx + 3, cy], [cx + 7, cy - 3], [cx + 6, cy + 4]], hex("#7DD3FC"));
        layer.diamond(cx, cy + 1, 2, hex("#FFFFFF"));
      },
    });
  }

  // Row 2: Eclipse Warden (Violet & Gold orbiting solar eclipse corona)
  for (let f = 0; f < BLIND_FRAMES; f++) {
    drawBlindChip(atlas, f * BLIND_SIZE, 2 * BLIND_SIZE, f, {
      rimDark: hex("#4C1D95"), rimMid: hex("#8B5CF6"), notch: hex("#FDE047"),
      faceDark: hex("#1E1B4B"), faceMid: hex("#2E1065"),
      drawEmblem(layer, cx, cy, phase) {
        // Radiant sun behind orbiting moon shadow
        layer.circle(cx, cy, 7, hex("#F59E0B"));
        layer.circle(cx, cy, 6, hex("#FEF08A"));
        const ox = Math.round(Math.cos(phase) * 2.5);
        const oy = Math.round(Math.sin(phase) * 1.5);
        layer.circle(cx + ox, cy + oy, 5, hex("#090514"));
        // Diamond glint orbiting rim
        const gx = Math.round(cx - Math.cos(phase) * 7);
        const gy = Math.round(cy - Math.sin(phase) * 7);
        layer.diamond(gx, gy, 2, hex("#FFFFFF"));
      },
    });
  }

  return atlas;
}

// =========================================================================
// MOD ICON (34x34 1x, 68x68 2x — Crisp Shattered Realms Tree emblem)
// =========================================================================

function buildIconAtlas() {
  const icon = new Canvas(ICON_SIZE, ICON_SIZE);
  const ink = hex("#0F1224");
  const goldHi = hex("#FEF08A");
  const gold = hex("#F59E0B");
  const goldLo = hex("#B45309");
  const bgTop = hex("#0B1633");
  const bgBot = hex("#1E293B");

  for (let y = 0; y < ICON_SIZE; y++) {
    for (let x = 0; x < ICON_SIZE; x++) {
      const dx = Math.min(x, ICON_SIZE - 1 - x);
      const dy = Math.min(y, ICON_SIZE - 1 - y);
      if ((dx === 0 && dy <= 1) || (dx === 1 && dy === 0)) continue;
      const d = Math.min(dx, dy);
      if (d === 0 || (dx === 1 && dy === 1)) icon.set(x, y, ink);
      else if (d === 1) icon.set(x, y, (x < 17 || y < 17) ? goldHi : goldLo);
      else if (d === 2) icon.set(x, y, gold);
      else {
        const thresh = (BAYER4[y & 3][x & 3] + 0.5) / 16;
        icon.set(x, y, (y / ICON_SIZE) > thresh ? bgBot : bgTop);
      }
    }
  }

  const fg = new Canvas(ICON_SIZE, ICON_SIZE);
  fg.circle(17, 17, 11, hex("#D97706"), true, 1.5);
  fg.line(17, 27, 17, 13, hex("#F59E0B"), 2);
  fg.line(17, 23, 11, 27, hex("#D97706"), 1);
  fg.line(17, 23, 23, 27, hex("#D97706"), 1);
  fg.circle(17, 13, 6, hex("#14B8A6"));
  fg.circle(12, 15, 4, hex("#0F766E"));
  fg.circle(22, 15, 4, hex("#0F766E"));
  // 5 bright elemental star nodes
  fg.diamond(11, 14, 2, hex("#EF4444"));
  fg.diamond(23, 14, 2, hex("#38BDF8"));
  fg.diamond(14, 9, 2, hex("#4ADE80"));
  fg.diamond(20, 9, 2, hex("#A855F7"));
  fg.diamond(17, 13, 2, hex("#FEF08A"));
  fg.set(17, 13, hex("#FFFFFF"));

  icon.blitLayer(fg, 0, 0, hex("#090B1A"), 0, { x: 3, y: 3, w: ICON_SIZE - 6, h: ICON_SIZE - 6 });
  return icon;
}

export function buildAllAtlases() {
  // 1. sr_jokers (5x3)
  const jSpec = ATLAS_SPECS.sr_jokers;
  const jokers = new Canvas(jSpec.cols * CARD_W, jSpec.rows * CARD_H);
  const jokerPainters = [
    // Row 0: 5 Iconic SR Heroes
    drawJokerHakuto, drawJokerSekien, drawJokerShadow, drawJokerAoiro, drawJokerKaijin,
    // Row 1: Terrain & Chain Engines
    drawJokerGlacialBridge, drawJokerWildfireEngine, drawJokerSteamVent, drawJokerTectonicWall, drawJokerRiftChasm,
    // Row 2: Conduit, Legendary Tree, Snare, Eclipse, Forge
    drawJokerStarlightConduit, drawJokerTree, drawJokerBriarSnare, drawJokerEclipseCatalyst, drawJokerAstralForge,
  ];
  jokerPainters.forEach((fn, idx) => {
    const col = idx % jSpec.cols;
    const row = Math.floor(idx / jSpec.cols);
    fn(jokers, col * CARD_W, row * CARD_H);
  });

  // 2. sr_decks (5x1)
  const dSpec = ATLAS_SPECS.sr_decks;
  const decks = new Canvas(dSpec.cols * CARD_W, dSpec.rows * CARD_H);
  [drawDeckAstrolabe, drawDeckGlacialMirror, drawDeckWildfireForge, drawDeckRiftChasm, drawDeckTree].forEach((fn, i) => {
    fn(decks, i * CARD_W, 0);
  });

  // 3. sr_consumables (6x1)
  const cSpec = ATLAS_SPECS.sr_consumables;
  const consumables = new Canvas(cSpec.cols * CARD_W, cSpec.rows * CARD_H);
  [
    drawConsFrostSeal, drawConsWildfireScroll, drawConsRiftShift,
    drawConsBriarBind, drawConsStormCall, drawConsWorldTreeSeed,
  ].forEach((fn, i) => fn(consumables, i * CARD_W, 0));

  // 4. sr_vouchers (4x1)
  const vSpec = ATLAS_SPECS.sr_vouchers;
  const vouchers = new Canvas(vSpec.cols * CARD_W, vSpec.rows * CARD_H);
  [
    drawVoucherAstrolabeLens, drawVoucherObservatory,
    drawVoucherCrucible, drawVoucherCatalystNexus,
  ].forEach((fn, i) => fn(vouchers, i * CARD_W, 0));

  // 5. sr_blinds (21x3 animated)
  const blinds = buildBlindsAtlas();

  // 6. sr_icon (34x34)
  const icon = buildIconAtlas();

  return {
    sr_jokers: jokers,
    sr_decks: decks,
    sr_consumables: consumables,
    sr_vouchers: vouchers,
    sr_blinds: blinds,
    sr_icon: icon,
  };
}
