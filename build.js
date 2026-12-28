const fs = require("fs");
const path = require("path");

const root = __dirname;
const srcDir = path.join(root, "src");
const distDir = path.join(root, "dist");
if (!fs.existsSync(distDir)) fs.mkdirSync(distDir);

const files = fs.readdirSync(srcDir).filter((f) => f.endsWith(".lua")).sort();
const MAP = {
  "\u2014": "-", "\u2013": "-", "\u00b7": ".", "\u2026": "...",
  "\u201c": '"', "\u201d": '"', "\u2018": "'", "\u2019": "'", "\u00a0": " ",
};
function toAscii(text) {
  let out = "";
  for (const ch of text) {
    const code = ch.codePointAt(0);
    if (code < 128) out += ch;
    else if (MAP[ch] !== undefined) out += MAP[ch];
    else out += "?";
  }
  return out;
}

const parts = ["--[[ MM2 Fucker By psych0pat3 - standalone MM2 cheat suite - loadstring ready ]]\n"];
for (const f of files) {
  let text = fs.readFileSync(path.join(srcDir, f), "utf8").replace(/^\uFEFF/, "").replace(/\r\n/g, "\n");
  parts.push("-- ==== " + f + " ====\n");
  parts.push(text);
  if (!text.endsWith("\n")) parts.push("\n");
}
const final = toAscii(parts.join(""));
const outPath = path.join(distDir, "mm2_fucker.lua");
fs.writeFileSync(outPath, final, "utf8");
// Keep the legacy filename as an identical copy for existing loaders/scripts.
fs.writeFileSync(path.join(distDir, "vertex_mm2.lua"), final, "utf8");
console.log(`built ${outPath} (${files.length} files, ${final.split("\n").length} lines, ${Buffer.byteLength(final)} bytes)`);
