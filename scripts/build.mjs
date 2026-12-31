#!/usr/bin/env node
// Deterministic zero-dependency pixel-art atlas builder, ZIP packager,
// SHA256 writer, and public-repo boundary scanner for Hoshivel/sr-balatro v1.0.0.

import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";
import { buildAllAtlases, crc32 } from "./gen-assets.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, "sr_balatro.json"), "utf8"));
const MOD_VERSION = manifest.version;
const ZIP_NAME = `sr-balatro-${MOD_VERSION}-smods.zip`;
const ZIP_TOP_DIR = "sr-balatro";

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
    lfh.writeUInt16LE(20, 4);
    lfh.writeUInt16LE(0x0800, 6);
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
    cdh.writeUInt16LE(20, 4);
    cdh.writeUInt16LE(20, 6);
    cdh.writeUInt16LE(0x0800, 8);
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

function removeObsoleteAssets(expectedNames) {
  for (const scaleDir of ["assets/1x", "assets/2x"]) {
    const fullDir = path.join(ROOT, scaleDir);
    if (!fs.existsSync(fullDir)) continue;
    for (const name of fs.readdirSync(fullDir)) {
      if (name.endsWith(".png") && !expectedNames.has(name)) {
        fs.unlinkSync(path.join(fullDir, name));
      }
    }
  }
}

function main() {
  // 1. Generate deterministic 1x & 2x pixel-art atlases and icon.
  const atlases = buildAllAtlases();
  const expectedFiles = new Set();

  for (const [key, canvas1x] of Object.entries(atlases)) {
    const fileName = `${key}.png`;
    expectedFiles.add(fileName);
    const canvas2x = canvas1x.scale2x();
    writeFileEnsureDir(path.join(ROOT, "assets/1x", fileName), canvas1x.toPNG());
    writeFileEnsureDir(path.join(ROOT, "assets/2x", fileName), canvas2x.toPNG());
  }
  removeObsoleteAssets(expectedFiles);
  console.log(`[OK] Generated ${expectedFiles.size} 1x & 2x PNG atlases in assets/1x and assets/2x`);

  // 2. Run strict public-repo boundary scan before packaging.
  runBoundaryScan();

  // 3. Clean stale zips in dist/ and package current version deterministically.
  const distDir = path.join(ROOT, "dist");
  fs.mkdirSync(distDir, { recursive: true });
  for (const name of fs.readdirSync(distDir)) {
    if (name.endsWith("-smods.zip") && name !== ZIP_NAME) {
      fs.unlinkSync(path.join(distDir, name));
    }
  }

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
  const zipPath = path.join(distDir, ZIP_NAME);
  fs.writeFileSync(zipPath, zipBuf);

  const sha = crypto.createHash("sha256").update(zipBuf).digest("hex");
  const sumsPath = path.join(distDir, "SHA256SUMS.txt");
  fs.writeFileSync(sumsPath, `${sha}  ${ZIP_NAME}\n`);

  console.log(`[OK] Packaged dist/${ZIP_NAME} (${zipBuf.length} bytes, ${entries.length} files)`);
  console.log(`[OK] Wrote dist/SHA256SUMS.txt (${sha})`);
}

main();
