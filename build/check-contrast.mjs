#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const rootDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const MIN_RATIO = 4.5;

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

function flatten(node, prefix = [], out = new Map()) {
  for (const [k, v] of Object.entries(node)) {
    if (k.startsWith("$") && k !== "$root") continue;
    if (!v || typeof v !== "object" || Array.isArray(v)) continue;
    const next = k === "$root" ? prefix : [...prefix, k];
    if ("$value" in v) out.set(next.join("."), v.$value);
    else flatten(v, next, out);
  }
  return out;
}

function resolveHex(name, map) {
  const val = map.get(name);
  if (!val) throw new Error(`Missing token ${name}`);
  if (typeof val === "string" && val.startsWith("{") && val.endsWith("}")) {
    return resolveHex(val.slice(1, -1).replace(/\.\$root$/, ""), map);
  }
  return val.hex.toUpperCase();
}

function relativeLuminance(hex) {
  const rgb = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255);
  const lin = rgb.map((c) => (c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
}

function contrastRatio(hexA, hexB) {
  const l1 = relativeLuminance(hexA);
  const l2 = relativeLuminance(hexB);
  const hi = Math.max(l1, l2);
  const lo = Math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

const PAIRS = [
  ["color.text.primary", "color.bg.page"],
  ["color.text.primary", "color.bg.surface"],
  ["color.text.primary", "color.bg.card"],
  ["color.text.primary", "color.bg.hover"],
  ["color.text.secondary", "color.bg.page"],
  ["color.text.secondary", "color.bg.surface"],
  ["color.text.secondary", "color.bg.card"],
  ["color.text.secondary", "color.bg.hover"],
  ["color.text.muted", "color.bg.page"],
  ["color.text.muted", "color.bg.surface"],
  ["color.text.muted", "color.bg.card"],
  ["color.text.muted", "color.bg.hover"],
  ["color.accent", "color.bg.page"],
  ["color.accent", "color.bg.surface"],
  ["color.accent", "color.bg.card"],
  ["color.accent", "color.bg.hover"],
  ["color.accent.hover", "color.bg.page"],
  ["color.accent.hover", "color.bg.surface"],
  ["color.accent.hover", "color.bg.card"],
  ["color.accent.hover", "color.bg.hover"],
  ["color.on-accent", "color.accent"],
  ["color.on-accent", "color.accent.hover"],
  ["color.rune-panel.fg", "color.rune-panel.bg"],
  ["color.rune-panel.meta", "color.rune-panel.bg"],
  ["color.rune-panel.link", "color.rune-panel.bg"],
  ["color.rune-panel.fg", "color.rune-panel.hover"],
  ["color.rune-panel.meta", "color.rune-panel.hover"],
  ["color.rune-panel.link", "color.rune-panel.hover"],
  ["color.label.attested.fg", "color.label.attested.bg"],
  ["color.label.reconstructed.fg", "color.label.reconstructed.bg"],
  ["color.nav.active.fg", "color.nav.active.bg"],
];

const lightMap = flatten(readJson("tokens/base/color.json"));
const nightMap = flatten(deepMerge(readJson("tokens/base/color.json"), readJson("tokens/themes/night.json")));

const rows = [];
let failed = 0;
let lowestLight = { pair: "", ratio: Infinity };
let lowestNight = { pair: "", ratio: Infinity };

for (const [fg, bg] of PAIRS) {
  const lFg = resolveHex(fg, lightMap);
  const lBg = resolveHex(bg, lightMap);
  const dFg = resolveHex(fg, nightMap);
  const dBg = resolveHex(bg, nightMap);
  const lRatio = contrastRatio(lFg, lBg);
  const dRatio = contrastRatio(dFg, dBg);
  const lPass = lRatio >= MIN_RATIO;
  const dPass = dRatio >= MIN_RATIO;
  if (!lPass || !dPass) failed++;
  if (lRatio < lowestLight.ratio) lowestLight = { pair: `${fg} on ${bg}`, ratio: lRatio };
  if (dRatio < lowestNight.ratio) lowestNight = { pair: `${fg} on ${bg}`, ratio: dRatio };
  rows.push(
    `| \`${fg}\` on \`${bg}\` | \`${lFg}\` / \`${lBg}\` | **${lRatio.toFixed(2)}:1** | ${lPass ? "PASS" : "FAIL"} | \`${dFg}\` / \`${dBg}\` | **${dRatio.toFixed(2)}:1** | ${dPass ? "PASS" : "FAIL"} |`,
  );
}

const BLUE_ACCENT_LIGHT = {
  "color.accent": "#1F5673",
  "color.accent.hover": "#153D52",
  "color.on-accent": "#FFFFFF",
  "color.rune-panel.link": "#A9CFE3",
  "color.focus": "#1F5673",
};

const BLUE_ACCENT_NIGHT = {
  "color.accent": "#8DBBD6",
  "color.accent.hover": "#A9CFE3",
  "color.on-accent": "#161513",
  "color.rune-panel.link": "#A9CFE3",
  "color.focus": "#8DBBD6",
};

const BLUE_ACCENT_PAIRS = [
  ["color.accent", "color.bg.page"],
  ["color.accent", "color.bg.surface"],
  ["color.accent", "color.bg.card"],
  ["color.accent", "color.bg.hover"],
  ["color.accent.hover", "color.bg.page"],
  ["color.accent.hover", "color.bg.surface"],
  ["color.accent.hover", "color.bg.card"],
  ["color.accent.hover", "color.bg.hover"],
  ["color.on-accent", "color.accent"],
  ["color.on-accent", "color.accent.hover"],
  ["color.rune-panel.link", "color.rune-panel.bg"],
  ["color.rune-panel.link", "color.rune-panel.hover"],
];

function resolveWithOverride(name, map, overrides) {
  if (overrides && Object.prototype.hasOwnProperty.call(overrides, name)) {
    return overrides[name].toUpperCase();
  }
  return resolveHex(name, map);
}

const blueRows = [];
let blueFailed = 0;
let blueLowestLight = { pair: "", ratio: Infinity };
let blueLowestNight = { pair: "", ratio: Infinity };

for (const [fg, bg] of BLUE_ACCENT_PAIRS) {
  const lFg = resolveWithOverride(fg, lightMap, BLUE_ACCENT_LIGHT);
  const lBg = resolveWithOverride(bg, lightMap, BLUE_ACCENT_LIGHT);
  const dFg = resolveWithOverride(fg, nightMap, BLUE_ACCENT_NIGHT);
  const dBg = resolveWithOverride(bg, nightMap, BLUE_ACCENT_NIGHT);
  const lRatio = contrastRatio(lFg, lBg);
  const dRatio = contrastRatio(dFg, dBg);
  const lPass = lRatio >= MIN_RATIO;
  const dPass = dRatio >= MIN_RATIO;
  if (!lPass || !dPass) blueFailed++;
  if (lRatio < blueLowestLight.ratio) blueLowestLight = { pair: `${fg} on ${bg}`, ratio: lRatio };
  if (dRatio < blueLowestNight.ratio) blueLowestNight = { pair: `${fg} on ${bg}`, ratio: dRatio };
  blueRows.push(
    `| \`${fg}\` on \`${bg}\` | \`${lFg}\` / \`${lBg}\` | **${lRatio.toFixed(2)}:1** | ${lPass ? "PASS" : "FAIL"} | \`${dFg}\` / \`${dBg}\` | **${dRatio.toFixed(2)}:1** | ${dPass ? "PASS" : "FAIL"} |`,
  );
}

const totalFailed = failed + blueFailed;

const report = `# Contrast Report

Minimum required WCAG 2.1 contrast ratio for all text pairs: **${MIN_RATIO}:1**.

- **Lowest light ratio:** ${lowestLight.ratio.toFixed(2)}:1 (\`${lowestLight.pair}\`)
- **Lowest night ratio:** ${lowestNight.ratio.toFixed(2)}:1 (\`${lowestNight.pair}\`)
- **Result:** ${failed === 0 ? "ALL PASS" : `${failed} FAILING`}

| Text pair | Light fg / bg | Light ratio | Light | Night fg / bg | Night ratio | Night |
| --- | --- | --- | --- | --- | --- | --- |
${rows.join("\n")}

## Blue Accent Preset (\`WurdaAccent.blue\`)

- **Lowest light ratio:** ${blueLowestLight.ratio.toFixed(2)}:1 (\`${blueLowestLight.pair}\`)
- **Lowest night ratio:** ${blueLowestNight.ratio.toFixed(2)}:1 (\`${blueLowestNight.pair}\`)
- **Result:** ${blueFailed === 0 ? "ALL PASS" : `${blueFailed} FAILING`}

| Text pair | Light fg / bg | Light ratio | Light | Night fg / bg | Night ratio | Night |
| --- | --- | --- | --- | --- | --- | --- |
${blueRows.join("\n")}
`;

const reportPath = path.join(rootDir, "build/contrast-report.md");
fs.writeFileSync(reportPath, report, "utf8");
console.log(`Wrote build/contrast-report.md (default lowest light: ${lowestLight.ratio.toFixed(2)}:1, night: ${lowestNight.ratio.toFixed(2)}:1; blue lowest light: ${blueLowestLight.ratio.toFixed(2)}:1, night: ${blueLowestNight.ratio.toFixed(2)}:1)`);
if (totalFailed > 0) {
  console.error(`ERROR: ${totalFailed} text pair(s) failed WCAG ${MIN_RATIO}:1 contrast.`);
  process.exit(1);
}
