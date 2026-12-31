#!/usr/bin/env node
// Verification runner for Hoshivel/sr-balatro v1.0.0 (zero npm dependencies).
// Runs luac5.1 syntax checks, dual-runtime LuaJIT + Lua 5.1 test suites,
// sr_balatro.json & package.json validation, 1x/2x PNG CRC32/IDAT inflate checks,
// and ZIP entry CRC32/inflate + SHA256SUMS filename verification.

import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";
import crypto from "node:crypto";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { ATLAS_SPECS, crc32 } from "./gen-assets.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

function assert(cond, msg) {
  if (!cond) {
    throw new Error(`CHECK FAILED: ${msg}`);
  }
}

function collectLuaFiles(dir) {
  const out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === ".git" || entry.name === "dist" || entry.name === "node_modules") continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      out.push(...collectLuaFiles(full));
    } else if (entry.name.endsWith(".lua")) {
      out.push(full);
    }
  }
  return out.sort();
}

function checkPng(relPath, expectedW, expectedH) {
  const full = path.join(ROOT, relPath);
  assert(fs.existsSync(full), `Missing PNG: ${relPath}`);
  const buf = fs.readFileSync(full);
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  assert(buf.length > 33, `PNG too small: ${relPath}`);
  assert(buf.subarray(0, 8).equals(sig), `Invalid PNG signature: ${relPath}`);

  let pos = 8;
  let w = 0;
  let h = 0;
  let colorType = -1;
  let sawIhdr = false;
  let sawIend = false;
  const idatParts = [];

  while (pos < buf.length) {
    assert(pos + 12 <= buf.length, `Truncated PNG chunk in ${relPath}`);
    const length = buf.readUInt32BE(pos);
    const typeBuf = buf.subarray(pos + 4, pos + 8);
    const type = typeBuf.toString("ascii");
    const dataStart = pos + 8;
    const dataEnd = dataStart + length;
    assert(dataEnd + 4 <= buf.length, `Truncated PNG chunk payload in ${relPath} (${type})`);
    const payload = buf.subarray(dataStart, dataEnd);
    const expectedCrc = buf.readUInt32BE(dataEnd);
    const actualCrc = crc32(Buffer.concat([typeBuf, payload]));
    assert(actualCrc === expectedCrc, `PNG CRC32 mismatch in ${relPath} chunk ${type}`);

    if (type === "IHDR") {
      assert(!sawIhdr && length === 13, `Invalid IHDR in ${relPath}`);
      w = payload.readUInt32BE(0);
      h = payload.readUInt32BE(4);
      const bitDepth = payload[8];
      colorType = payload[9];
      assert(bitDepth === 8, `Expected 8-bit PNG in ${relPath}, got ${bitDepth}`);
      sawIhdr = true;
    } else if (type === "IDAT") {
      idatParts.push(payload);
    } else if (type === "IEND") {
      sawIend = true;
      pos = dataEnd + 4;
      break;
    }
    pos = dataEnd + 4;
  }

  assert(sawIhdr && sawIend, `Missing IHDR/IEND in ${relPath}`);
  assert(w === expectedW && h === expectedH, `${relPath} dimensions ${w}x${h} != ${expectedW}x${expectedH}`);
  assert(colorType === 6, `${relPath} must be RGBA (colorType 6), got ${colorType}`);
  assert(idatParts.length > 0, `Missing IDAT chunks in ${relPath}`);

  const inflated = zlib.inflateSync(Buffer.concat(idatParts));
  const expectedRawLen = (expectedW * 4 + 1) * expectedH;
  assert(inflated.length === expectedRawLen, `${relPath} inflated IDAT size ${inflated.length} != ${expectedRawLen}`);
  console.log(`[OK] PNG ${relPath}: ${w}x${h} RGBA, CRC32 & IDAT verified (${buf.length} bytes)`);
}

function verifyZipEntries(buf) {
  let eocdOffset = -1;
  for (let i = buf.length - 22; i >= Math.max(0, buf.length - 65557); i--) {
    if (buf.readUInt32LE(i) === 0x06054b50) {
      eocdOffset = i;
      break;
    }
  }
  assert(eocdOffset >= 0, "ZIP missing EOCD record");
  const totalEntries = buf.readUInt16LE(eocdOffset + 10);
  const cdOffset = buf.readUInt32LE(eocdOffset + 16);

  const names = [];
  let pos = cdOffset;
  for (let i = 0; i < totalEntries; i++) {
    assert(buf.readUInt32LE(pos) === 0x02014b50, "ZIP invalid central directory entry");
    const method = buf.readUInt16LE(pos + 10);
    const cdCrc = buf.readUInt32LE(pos + 16);
    const compSize = buf.readUInt32LE(pos + 20);
    const uncompSize = buf.readUInt32LE(pos + 24);
    const nameLen = buf.readUInt16LE(pos + 28);
    const extraLen = buf.readUInt16LE(pos + 30);
    const commentLen = buf.readUInt16LE(pos + 32);
    const localOffset = buf.readUInt32LE(pos + 42);
    const name = buf.subarray(pos + 46, pos + 46 + nameLen).toString("utf8");

    assert(buf.readUInt32LE(localOffset) === 0x04034b50, `Invalid LFH for ZIP entry ${name}`);
    const lfhNameLen = buf.readUInt16LE(localOffset + 26);
    const lfhExtraLen = buf.readUInt16LE(localOffset + 28);
    const lfhCrc = buf.readUInt32LE(localOffset + 14);
    assert(lfhCrc === cdCrc, `LFH/CD CRC32 mismatch for ZIP entry ${name}`);

    const dataStart = localOffset + 30 + lfhNameLen + lfhExtraLen;
    const compData = buf.subarray(dataStart, dataStart + compSize);
    let rawData;
    if (method === 0) {
      rawData = compData;
    } else if (method === 8) {
      rawData = zlib.inflateRawSync(compData);
    } else {
      throw new Error(`Unsupported ZIP compression method ${method} for ${name}`);
    }
    assert(rawData.length === uncompSize, `ZIP size mismatch for ${name}`);
    assert(crc32(rawData) === cdCrc, `ZIP payload CRC32 mismatch for ${name}`);

    names.push(name);
    pos += 46 + nameLen + extraLen + commentLen;
  }
  return names;
}

function main() {
  // 1. Validate package.json has zero dependencies and v1.0.0.
  const pkg = JSON.parse(fs.readFileSync(path.join(ROOT, "package.json"), "utf8"));
  assert(pkg.name === "sr-balatro", "package.json name mismatch");
  assert(pkg.version === "1.0.0", `package.json version expected 1.0.0, got ${pkg.version}`);
  assert(pkg.license === "Apache-2.0", "package.json license mismatch");
  for (const field of ["dependencies", "devDependencies", "peerDependencies", "optionalDependencies"]) {
    assert(!pkg[field] || Object.keys(pkg[field]).length === 0, `package.json must have zero ${field}`);
  }
  console.log("[OK] package.json v1.0.0 zero-dependency check passed");

  // 2. Validate sr_balatro.json schema.
  const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, "sr_balatro.json"), "utf8"));
  const required = {
    id: "sr_balatro",
    name: "Shattered Realms: Elemental Chains",
    display_name: "Shattered Realms",
    prefix: "srm",
    main_file: "main.lua",
    priority: 0,
    badge_colour: "D97706",
    badge_text_colour: "FFFFFF",
    version: pkg.version,
  };
  for (const [k, v] of Object.entries(required)) {
    assert(manifest[k] === v, `sr_balatro.json field ${k} expected ${JSON.stringify(v)}, got ${JSON.stringify(manifest[k])}`);
  }
  assert(Array.isArray(manifest.author) && manifest.author[0] === "Hoshivel", "sr_balatro.json author invalid");
  assert(Array.isArray(manifest.dependencies) && manifest.dependencies[0] === "Steamodded (>=1.0.0~BETA)",
    "sr_balatro.json dependencies invalid");
  assert(typeof manifest.description === "string" && manifest.description.includes("https://sr.hoshivel.com")
    && manifest.description.includes("https://demo.sr.hoshivel.com"), "sr_balatro.json description missing links");
  console.log("[OK] sr_balatro.json schema check passed");

  // 3. Syntax-check every .lua file with luac5.1 -p.
  const luaFiles = collectLuaFiles(ROOT);
  assert(luaFiles.length >= 14, `Expected >= 14 Lua files, found ${luaFiles.length}`);
  for (const file of luaFiles) {
    execFileSync("luac5.1", ["-p", file], { cwd: ROOT, stdio: "inherit" });
  }
  console.log(`[OK] luac5.1 -p syntax check passed (${luaFiles.length} files)`);

  // 4. Execute dual-runtime test suite on LuaJIT and Lua 5.1.
  console.log("--- Running tests under luajit ---");
  execFileSync("luajit", ["tests/run_tests.lua"], { cwd: ROOT, stdio: "inherit" });
  console.log("--- Running tests under lua5.1 ---");
  execFileSync("lua5.1", ["tests/run_tests.lua"], { cwd: ROOT, stdio: "inherit" });

  // 5. Verify all 1x and 2x PNG atlases (headers, CRC32, dimensions, IDAT inflate) & ensure obsolete sr_atlas.png is absent.
  for (const scaleDir of ["assets/1x", "assets/2x"]) {
    assert(!fs.existsSync(path.join(ROOT, scaleDir, "sr_atlas.png")), `Obsolete ${scaleDir}/sr_atlas.png must not exist`);
  }
  for (const [key, spec] of Object.entries(ATLAS_SPECS)) {
    const w1 = spec.cols * spec.cellW;
    const h1 = spec.rows * spec.cellH;
    checkPng(`assets/1x/${key}.png`, w1, h1);
    checkPng(`assets/2x/${key}.png`, w1 * 2, h1 * 2);
  }

  // 6. Verify dist ZIP CRC32/inflate & SHA256SUMS.txt hash + filename column.
  const zipName = `sr-balatro-${pkg.version}-smods.zip`;
  const zipPath = path.join(ROOT, "dist", zipName);
  const sumsPath = path.join(ROOT, "dist", "SHA256SUMS.txt");
  assert(fs.existsSync(zipPath), `Missing ${zipPath} — run npm run build first`);
  assert(fs.existsSync(sumsPath), `Missing ${sumsPath} — run npm run build first`);

  const zipBuf = fs.readFileSync(zipPath);
  const sumParts = fs.readFileSync(sumsPath, "utf8").trim().split(/\s+/);
  assert(sumParts.length === 2, `SHA256SUMS.txt must have hash and filename columns, got: ${sumParts.join(" ")}`);
  const [expectedSha, listedName] = sumParts;
  assert(listedName === zipName, `SHA256SUMS.txt filename mismatch: expected ${zipName}, got ${listedName}`);
  const actualSha = crypto.createHash("sha256").update(zipBuf).digest("hex");
  assert(actualSha === expectedSha, `SHA256 mismatch: expected ${expectedSha}, actual ${actualSha}`);

  const entries = verifyZipEntries(zipBuf);
  assert(entries.every((n) => n.startsWith("sr-balatro/")), "All ZIP entries must live under sr-balatro/");
  const expectedEntries = [
    "sr-balatro/sr_balatro.json",
    "sr-balatro/main.lua",
    "sr-balatro/src/chain_engine.lua",
    "sr-balatro/src/jokers.lua",
    "sr-balatro/src/decks.lua",
    "sr-balatro/src/consumables.lua",
    "sr-balatro/src/vouchers.lua",
    "sr-balatro/src/blinds.lua",
    "sr-balatro/src/challenges.lua",
    "sr-balatro/src/ui_about.lua",
    "sr-balatro/localization/en-us.lua",
    "sr-balatro/localization/zh_CN.lua",
    "sr-balatro/localization/zh_TW.lua",
    "sr-balatro/localization/ja.lua",
    "sr-balatro/LICENSE",
    "sr-balatro/README.md",
  ];
  for (const key of Object.keys(ATLAS_SPECS)) {
    expectedEntries.push(`sr-balatro/assets/1x/${key}.png`);
    expectedEntries.push(`sr-balatro/assets/2x/${key}.png`);
  }
  for (const mustHave of expectedEntries) {
    assert(entries.includes(mustHave), `ZIP missing entry: ${mustHave}`);
  }
  console.log(`[OK] ZIP CRC32/inflate & SHA256SUMS verified (${entries.length} entries, ${actualSha.slice(0, 12)}...)`);
  console.log("[ALL CHECKS PASSED]");
}

main();
