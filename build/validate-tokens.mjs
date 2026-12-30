#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const rootDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

const REQUIRED_COLORS = [
  "color.bg.page",
  "color.bg.surface",
  "color.bg.card",
  "color.bg.hover",
  "color.border",
  "color.text.primary",
  "color.text.secondary",
  "color.text.muted",
  "color.accent",
  "color.accent.hover",
  "color.on-accent",
  "color.rune-panel.bg",
  "color.rune-panel.fg",
  "color.rune-panel.meta",
  "color.rune-panel.link",
  "color.rune-panel.hover",
  "color.label.attested.bg",
  "color.label.attested.fg",
  "color.label.reconstructed.bg",
  "color.label.reconstructed.fg",
  "color.nav.active.bg",
  "color.nav.active.fg",
  "color.focus",
];

function readJson(relPath) {
  return JSON.parse(fs.readFileSync(path.join(rootDir, relPath), "utf8"));
}

function deepMerge(target, source) {
  const out = { ...target };
  for (const [k, v] of Object.entries(source)) {
    if (v && typeof v === "object" && !Array.isArray(v) && out[k] && typeof out[k] === "object" && !Array.isArray(out[k]) && !("$value" in v)) {
      out[k] = deepMerge(out[k], v);
    } else {
      out[k] = v;
    }
  }
  return out;
}

function flattenTokens(node, prefix = [], inheritedType = undefined, out = new Map()) {
  const currentType = node.$type ?? inheritedType;
  for (const [key, val] of Object.entries(node)) {
    if (key.startsWith("$") && key !== "$root") continue;
    if (!val || typeof val !== "object" || Array.isArray(val)) continue;
    const nextPath = key === "$root" ? prefix : [...prefix, key];
    if ("$value" in val) {
      out.set(nextPath.join("."), {
        path: nextPath,
        name: nextPath.join("."),
        type: val.$type ?? currentType,
        value: val.$value,
        description: val.$description ?? "",
      });
    } else {
      flattenTokens(val, nextPath, currentType, out);
    }
  }
  return out;
}

function resolveColorHex(tokenName, map, stack = new Set()) {
  if (stack.has(tokenName)) throw new Error(`Circular token reference: ${[...stack, tokenName].join(" -> ")}`);
  const tok = map.get(tokenName);
  if (!tok) throw new Error(`Unknown token reference: ${tokenName}`);
  const v = tok.value;
  if (typeof v === "string" && v.startsWith("{") && v.endsWith("}")) {
    const ref = v.slice(1, -1).replace(/\.\$root$/, "");
    stack.add(tokenName);
    return resolveColorHex(ref, map, stack);
  }
  if (v && typeof v === "object" && v.colorSpace === "srgb" && Array.isArray(v.components) && v.components.length === 3 && typeof v.hex === "string") {
    if (!/^#[0-9A-Fa-f]{6}$/.test(v.hex)) throw new Error(`Invalid hex on ${tokenName}: ${v.hex}`);
    for (const c of v.components) {
      if (typeof c !== "number" || c < 0 || c > 1) throw new Error(`Invalid sRGB component on ${tokenName}: ${c}`);
    }
    const hexFromComp =
      "#" +
      v.components
        .map((c) => Math.round(c * 255).toString(16).padStart(2, "0"))
        .join("")
        .toUpperCase();
    if (hexFromComp !== v.hex.toUpperCase()) {
      throw new Error(`Color component/hex mismatch on ${tokenName}: components=${hexFromComp} hex=${v.hex}`);
    }
    return v.hex.toUpperCase();
  }
  throw new Error(`Invalid DTCG 2025.10 color value on ${tokenName}: ${JSON.stringify(v)}`);
}

// Minimal TTF cmap reader (formats 4 and 12) for dependency-free glyph checks.
function readTtfCodepoints(filePath) {
  const buf = fs.readFileSync(filePath);
  const numTables = buf.readUInt16BE(4);
  let cmapOffset = -1;
  for (let i = 0; i < numTables; i++) {
    const rec = 12 + i * 16;
    const tag = buf.toString("ascii", rec, rec + 4);
    if (tag === "cmap") {
      cmapOffset = buf.readUInt32BE(rec + 8);
      break;
    }
  }
  if (cmapOffset < 0) throw new Error(`No cmap table in ${filePath}`);
  const numRecords = buf.readUInt16BE(cmapOffset + 2);
  const cps = new Set();
  for (let i = 0; i < numRecords; i++) {
    const rec = cmapOffset + 4 + i * 8;
    const platformId = buf.readUInt16BE(rec);
    const encodingId = buf.readUInt16BE(rec + 2);
    if (!((platformId === 3 && (encodingId === 1 || encodingId === 10)) || platformId === 0)) continue;
    const sub = cmapOffset + buf.readUInt32BE(rec + 4);
    const format = buf.readUInt16BE(sub);
    if (format === 4) {
      const segCount = buf.readUInt16BE(sub + 6) / 2;
      const endCodes = sub + 14;
      const startCodes = endCodes + segCount * 2 + 2;
      const idDeltas = startCodes + segCount * 2;
      const idRangeOffsets = idDeltas + segCount * 2;
      for (let s = 0; s < segCount; s++) {
        const end = buf.readUInt16BE(endCodes + s * 2);
        const start = buf.readUInt16BE(startCodes + s * 2);
        const delta = buf.readInt16BE(idDeltas + s * 2);
        const roOffsetPos = idRangeOffsets + s * 2;
        const ro = buf.readUInt16BE(roOffsetPos);
        if (start === 0xffff) continue;
        for (let cp = start; cp <= end; cp++) {
          let gid = 0;
          if (ro === 0) {
            gid = (cp + delta) & 0xffff;
          } else {
            const addr = roOffsetPos + ro + (cp - start) * 2;
            const raw = buf.readUInt16BE(addr);
            gid = raw === 0 ? 0 : (raw + delta) & 0xffff;
          }
          if (gid !== 0) cps.add(cp);
        }
      }
    } else if (format === 12) {
      const numGroups = buf.readUInt32BE(sub + 12);
      for (let g = 0; g < numGroups; g++) {
        const off = sub + 16 + g * 12;
        const start = buf.readUInt32BE(off);
        const end = buf.readUInt32BE(off + 4);
        const startGid = buf.readUInt32BE(off + 8);
        for (let cp = start; cp <= end; cp++) {
          if (startGid + (cp - start) !== 0) cps.add(cp);
        }
      }
    }
  }
  return cps;
}

function parseCodepointList(list) {
  return list.map((s) => parseInt(s.replace(/^U\+/i, ""), 16));
}

function checkCodepoints(relFont, codepoints, label) {
  const cps = readTtfCodepoints(path.join(rootDir, relFont));
  const missing = codepoints.filter((cp) => !cps.has(cp));
  if (missing.length > 0) {
    throw new Error(
      `${label} (${relFont}) missing glyphs: ${missing.map((cp) => `U+${cp.toString(16).toUpperCase().padStart(4, "0")}`).join(", ")}`,
    );
  }
}

const baseRaw = [
  readJson("tokens/base/color.json"),
  readJson("tokens/base/typography.json"),
  readJson("tokens/base/metrics.json"),
].reduce((acc, obj) => deepMerge(acc, obj), {});
const nightRaw = deepMerge(baseRaw, readJson("tokens/themes/night.json"));

const lightMap = flattenTokens(baseRaw);
const nightMap = flattenTokens(nightRaw);

for (const name of REQUIRED_COLORS) {
  if (!lightMap.has(name)) throw new Error(`Missing light color token: ${name}`);
  if (!nightMap.has(name)) throw new Error(`Missing night color token: ${name}`);
  resolveColorHex(name, lightMap);
  resolveColorHex(name, nightMap);
}

for (const [name, tok] of lightMap.entries()) {
  if (!tok.type) throw new Error(`Token ${name} is missing $type`);
  if (tok.type === "dimension") {
    const v = tok.value;
    if (!v || typeof v !== "object" || typeof v.value !== "number" || typeof v.unit !== "string") {
      throw new Error(`Invalid DTCG 2025.10 dimension on ${name}: ${JSON.stringify(v)}`);
    }
  }
}

// Verify each font stack's PRIMARY bundled family covers the real dataset characters.
function hasTtfTable(filePath, tableTag) {
  const buf = fs.readFileSync(filePath);
  const numTables = buf.readUInt16BE(4);
  for (let i = 0; i < numTables; i++) {
    const rec = 12 + i * 16;
    if (buf.toString("ascii", rec, rec + 4) === tableTag) return true;
  }
  return false;
}

const STACK_PRIMARY_FILES = {
  "Inter": [
    "fonts/inter/Inter-Regular.ttf",
    "fonts/inter/Inter-Medium.ttf",
    "fonts/inter/Inter-SemiBold.ttf",
    "fonts/inter/Inter-Bold.ttf",
  ],
  "Source Serif 4": [
    "fonts/source-serif-4/SourceSerif4-Regular.ttf",
    "fonts/source-serif-4/SourceSerif4-Semibold.ttf",
    "fonts/source-serif-4/SourceSerif4-It.ttf",
  ],
  "Wurda Runes": [
    "fonts/wurda-runes/WurdaRunes-Regular.ttf",
    "fonts/wurda-runes/WurdaRunes-Bold.ttf",
  ],
  "Noto Sans Runic": [
    "fonts/noto-sans-runic/NotoSansRunic-Regular.ttf",
  ],
  "Noto Sans Gothic": [
    "fonts/noto-sans-gothic/NotoSansGothic-Regular.ttf",
  ],
};

const lemmaCharset = readJson("tokens/lemma-charset.json");
const lemmaNfc = parseCodepointList(lemmaCharset.nfc);
const lemmaNfd = parseCodepointList(lemmaCharset.nfd);
if (lemmaCharset.displayNormalization !== "NFD") {
  throw new Error("Expected tokens/lemma-charset.json displayNormalization to be NFD");
}

// Ensure every character in the lemma dataset (including U+01EB ǫ and U+01ED ǭ)
// normalizes to codepoints covered strictly by the FIRST family in font.family.lemma.
const lemmaFirst = lightMap.get("font.family.lemma").value[0];
const lemmaFiles = STACK_PRIMARY_FILES[lemmaFirst];
if (!lemmaFiles) throw new Error(`Unknown primary lemma font family: ${lemmaFirst}`);
for (const sample of ["ǫ", "ǭ", "ǫ\u0302", "ą", "ō", "ū", "þ", "ð"]) {
  const decomposed = [...sample.normalize("NFD")].map((c) => c.codePointAt(0));
  for (const f of lemmaFiles) {
    checkCodepoints(f, decomposed, `font.family.lemma[0] (${lemmaFirst}) NFD sample`);
  }
}
for (const f of lemmaFiles) {
  checkCodepoints(f, lemmaNfd, `font.family.lemma[0] (${lemmaFirst}) real lexicon NFD charset (${lemmaCharset.source})`);
}

// Verify font.family.ui[0] covers all precomposed NFC characters directly.
const uiFirst = lightMap.get("font.family.ui").value[0];
const uiFiles = STACK_PRIMARY_FILES[uiFirst];
if (!uiFiles) throw new Error(`Unknown primary UI font family: ${uiFirst}`);
for (const f of uiFiles) {
  checkCodepoints(f, lemmaNfc, `font.family.ui[0] (${uiFirst}) real lexicon NFC charset`);
}

// Verify font.family.runic[0] covers all five runic alphabets, keyboard long-press forms, word dividers, space, and ZWJ.
const runicFirst = lightMap.get("font.family.runic").value[0];
const runicFiles = STACK_PRIMARY_FILES[runicFirst];
if (!runicFiles) throw new Error(`Unknown primary runic font family: ${runicFirst}`);
const elderFuthark = [..."ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ"].map((c) => c.codePointAt(0));
const youngerFuthark = [..."ᚠᚢᚦᚬᚱᚴᚼᚾᛁᛅᛋᛏᛒᛘᛚᛦ"].map((c) => c.codePointAt(0));
const shortTwig = [..."ᚠᚢᚦᚭᚱᚴᚽᚿᛁᛆᛌᛐᛒᛙᛚᛧ"].map((c) => c.codePointAt(0));
const futhorc = [..."ᚠᚢᚦᚩᚱᚳᚷᚹᚻᚾᛁᛄᛇᛈᛉᛋᛏᛒᛖᛗᛚᛝᛟᛞᚪᚫᚣᛠᛣᛤᚸᛢᛥ"].map((c) => c.codePointAt(0));
const medievalAndForms = [..."ᚡᚤᚧᚮᚯᚵᚶᛂᛑᛓᛔᛛᛡᛯ"].map((c) => c.codePointAt(0));
const dividersAndControls = [0x0020, 0x16eb, 0x16ec, 0x16ed, 0x200d];
for (const f of runicFiles) {
  checkCodepoints(f, elderFuthark, `font.family.runic[0] (${runicFirst}) Elder Futhark (24)`);
  checkCodepoints(f, youngerFuthark, `font.family.runic[0] (${runicFirst}) Younger Futhark Long-Branch (16)`);
  checkCodepoints(f, shortTwig, `font.family.runic[0] (${runicFirst}) Younger Futhark Short-Twig (16)`);
  checkCodepoints(f, futhorc, `font.family.runic[0] (${runicFirst}) Anglo-Frisian Futhorc (33)`);
  checkCodepoints(f, medievalAndForms, `font.family.runic[0] (${runicFirst}) Medieval runes and long-press forms`);
  checkCodepoints(f, dividersAndControls, `font.family.runic[0] (${runicFirst}) word dividers, space, and U+200D ZWJ`);
  if (!hasTtfTable(path.join(rootDir, f), "GSUB")) {
    throw new Error(`${f} is missing OpenType GSUB table required for bindrunes`);
  }
}

// Also verify the secondary Noto Sans Runic fallback remains intact for unmapped signs (e.g. U+16A5).
const runicFallback = lightMap.get("font.family.runic").value[1];
if (runicFallback && STACK_PRIMARY_FILES[runicFallback]) {
  for (const f of STACK_PRIMARY_FILES[runicFallback]) {
    checkCodepoints(f, [0x16a5, 0x16e8, 0x16ee, 0x16f0], `font.family.runic[1] (${runicFallback}) fallback signs`);
  }
}

// Verify font.family.gothic[0] covers Gothic sample.
const gothicFirst = lightMap.get("font.family.gothic").value[0];
const gothicSample = [..."𐍅𐌿𐌻𐍆𐍃"].map((c) => c.codePointAt(0));
for (const f of STACK_PRIMARY_FILES[gothicFirst]) {
  checkCodepoints(f, gothicSample, `font.family.gothic[0] (${gothicFirst}) Gothic sample`);
}

console.log(
  `Validated ${lightMap.size} tokens (${REQUIRED_COLORS.length} semantic colors) and primary font stacks against ${lemmaCharset.nfc.length} NFC / ${lemmaCharset.nfd.length} NFD lexicon codepoints (${lemmaCharset.source}), all 5 runic alphabets + dividers + ZWJ/GSUB, and Gothic.`,
);
