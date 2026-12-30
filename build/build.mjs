#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import StyleDictionary from "style-dictionary";

const rootDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

const COLOR_ORDER = [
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

function ensureDir(dir) {
  fs.mkdirSync(dir, { recursive: true });
}

function writeFile(relPath, content) {
  const full = path.join(rootDir, relPath);
  ensureDir(path.dirname(full));
  fs.writeFileSync(full, content, "utf8");
}

function copyFile(srcRel, dstRel) {
  const src = path.join(rootDir, srcRel);
  const dst = path.join(rootDir, dstRel);
  ensureDir(path.dirname(dst));
  fs.copyFileSync(src, dst);
}

function toHex(token) {
  const v = token.$value ?? token.value;
  if (typeof v === "string" && /^#[0-9A-Fa-f]{6}$/.test(v)) return v.toUpperCase();
  if (v && typeof v === "object" && typeof v.hex === "string") return v.hex.toUpperCase();
  throw new Error(`Unexpected color token value for ${token.name}: ${JSON.stringify(v)}`);
}

function toCssVar(dotPath) {
  return `--wurda-${dotPath.replace(/\./g, "-")}`;
}

function toCamel(dotPath) {
  const parts = dotPath.split(".").map((p) => p.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase()));
  return parts
    .map((p, idx) => (idx === 0 ? p : p[0].toUpperCase() + p.slice(1)))
    .join("");
}

function toSwiftColorName(dotPath) {
  const stripped = dotPath.replace(/^color\./, "");
  return toCamel(stripped);
}

function toAssetName(dotPath) {
  return `wurda-${dotPath.replace(/\./g, "-")}`;
}

function hexToSwiftRgb(hex) {
  const r = (parseInt(hex.slice(1, 3), 16) / 255).toFixed(4);
  const g = (parseInt(hex.slice(3, 5), 16) / 255).toFixed(4);
  const b = (parseInt(hex.slice(5, 7), 16) / 255).toFixed(4);
  return { red: r, green: g, blue: b };
}

function hexToKotlinArgb(hex) {
  return `0xFF${hex.slice(1).toUpperCase()}`;
}

function pxToRem(px) {
  const rem = px / 16;
  return `${Number(rem.toFixed(4))}rem`;
}

function makeDictionary(sources) {
  return new StyleDictionary({
    usesDtcg: true,
    source: sources,
    log: { warnings: "warn", verbosity: "silent" },
    platforms: {
      meta: {
        transforms: ["name/kebab"],
        buildPath: "build/.tmp/",
        files: [],
      },
    },
  });
}

async function resolveTheme(sources) {
  const sd = makeDictionary(sources);
  await sd.hasInitialized;
  const resolved = await sd.getPlatformTokens("meta");
  const map = new Map();
  for (const tok of resolved.allTokens) {
    const cleanPath = tok.path.filter((p) => p !== "$root");
    map.set(cleanPath.join("."), tok);
  }
  return map;
}

const lightMap = await resolveTheme([
  "tokens/base/color.json",
  "tokens/base/typography.json",
  "tokens/base/metrics.json",
]);
const nightMap = await resolveTheme([
  "tokens/base/color.json",
  "tokens/base/typography.json",
  "tokens/base/metrics.json",
  "tokens/themes/night.json",
]);

const colorEntries = COLOR_ORDER.map((name) => {
  const lt = lightMap.get(name);
  const nt = nightMap.get(name);
  if (!lt || !nt) throw new Error(`Missing resolved color token: ${name}`);
  return {
    name,
    cssVar: toCssVar(name),
    swiftName: toSwiftColorName(name),
    assetName: toAssetName(name),
    kotlinName: toSwiftColorName(name),
    light: toHex(lt),
    night: toHex(nt),
    description: lt.$description ?? "",
  };
});

// 1. Web CSS tokens
const fontFamilyLines = ["ui", "lemma", "runic", "gothic"].map((k) => {
  const tok = lightMap.get(`font.family.${k}`);
  const val = (tok.$value ?? tok.value).map((f) => (f.includes(" ") ? `"${f}"` : f)).join(", ");
  return `  --wurda-font-family-${k}: ${val};`;
});

const fontSizeKeys = [
  "headword",
  "headword-compact",
  "title",
  "heading",
  "lemma-list",
  "body",
  "small",
  "label",
  "section-heading",
  "rune-panel",
  "rune-panel-compact",
];
const fontSizeLines = fontSizeKeys.map((k) => {
  const px = (lightMap.get(`font.size.${k}`).$value ?? lightMap.get(`font.size.${k}`).value).value;
  return `  --wurda-font-size-${k}: ${pxToRem(px)};`;
});

const fontWeightLines = ["regular", "medium", "semibold", "bold"].map((k) => {
  const w = lightMap.get(`font.weight.${k}`).$value ?? lightMap.get(`font.weight.${k}`).value;
  return `  --wurda-font-weight-${k}: ${w};`;
});

const trackingLines = ["section-heading", "rune-panel"].map((k) => {
  const t = lightMap.get(`font.tracking.${k}`).$value ?? lightMap.get(`font.tracking.${k}`).value;
  return `  --wurda-font-tracking-${k}: ${t}em;`;
});

const runeInlineScale = lightMap.get("font.scale.rune-inline").$value ?? lightMap.get("font.scale.rune-inline").value;

const lineHeightKeys = [
  "headword",
  "title",
  "heading",
  "lemma-list",
  "body",
  "small",
  "label",
  "section-heading",
  "rune-panel",
];
const lineHeightLines = lineHeightKeys.map((k) => {
  const lh = lightMap.get(`font.line-height.${k}`).$value ?? lightMap.get(`font.line-height.${k}`).value;
  return `  --wurda-line-height-${k}: ${lh};`;
});

const spaceKeys = ["1", "2", "3", "4", "5", "6", "8"];
const spaceLines = spaceKeys.map((k) => {
  const px = (lightMap.get(`space.${k}`).$value ?? lightMap.get(`space.${k}`).value).value;
  return `  --wurda-space-${k}: ${px}px;`;
});

const radiusKeys = ["control", "card", "rune-panel", "pill", "nav-pill"];
const radiusLines = radiusKeys.map((k) => {
  const px = (lightMap.get(`radius.${k}`).$value ?? lightMap.get(`radius.${k}`).value).value;
  return `  --wurda-radius-${k}: ${px}px;`;
});

const layoutKeys = ["max-width", "gutter", "compact-breakpoint", "min-touch-target"];
const layoutLines = layoutKeys.map((k) => {
  const px = (lightMap.get(`layout.${k}`).$value ?? lightMap.get(`layout.${k}`).value).value;
  return `  --wurda-layout-${k}: ${px}px;`;
});

const lightColorCss = colorEntries.map((c) => `  ${c.cssVar}: ${c.light.toLowerCase()};`);
const nightColorCss = colorEntries.map((c) => `  ${c.cssVar}: ${c.night.toLowerCase()};`);

const tokensCss = `/* Generated by build/build.mjs from tokens/. Do not edit manually. */

:root {
  color-scheme: light dark;

${lightColorCss.join("\n")}

${fontFamilyLines.join("\n")}
${fontWeightLines.join("\n")}
${fontSizeLines.join("\n")}
  --wurda-font-scale-rune-inline: ${runeInlineScale};
${trackingLines.join("\n")}
${lineHeightLines.join("\n")}

${spaceLines.join("\n")}

${radiusLines.join("\n")}

${layoutLines.join("\n")}
}

[data-theme="light"] {
  color-scheme: light;

${lightColorCss.join("\n")}
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
${nightColorCss.join("\n")}
  }
}

[data-theme="dark"] {
  color-scheme: dark;

${nightColorCss.join("\n")}
}
`;
writeFile("web/tokens.css", tokensCss);

// 2. Web fonts + fonts.css
const FONT_FILES = [
  { family: "Inter", weight: 400, style: "normal", srcDir: "inter", stem: "Inter-Regular", android: "inter_regular" },
  { family: "Inter", weight: 500, style: "normal", srcDir: "inter", stem: "Inter-Medium", android: "inter_medium" },
  { family: "Inter", weight: 600, style: "normal", srcDir: "inter", stem: "Inter-SemiBold", android: "inter_semibold" },
  { family: "Inter", weight: 700, style: "normal", srcDir: "inter", stem: "Inter-Bold", android: "inter_bold" },
  { family: "Source Serif 4", weight: 400, style: "normal", srcDir: "source-serif-4", stem: "SourceSerif4-Regular", android: "source_serif_4_regular" },
  { family: "Source Serif 4", weight: 600, style: "normal", srcDir: "source-serif-4", stem: "SourceSerif4-Semibold", android: "source_serif_4_semibold" },
  { family: "Source Serif 4", weight: 400, style: "italic", srcDir: "source-serif-4", stem: "SourceSerif4-It", android: "source_serif_4_italic" },
  { family: "Wurda Runes", weight: 400, style: "normal", srcDir: "wurda-runes", stem: "WurdaRunes-Regular", android: "wurda_runes_regular" },
  { family: "Wurda Runes", weight: 700, style: "normal", srcDir: "wurda-runes", stem: "WurdaRunes-Bold", android: "wurda_runes_bold" },
  { family: "Noto Sans Runic", weight: 400, style: "normal", srcDir: "noto-sans-runic", stem: "NotoSansRunic-Regular", android: "noto_sans_runic_regular" },
  { family: "Noto Sans Gothic", weight: 400, style: "normal", srcDir: "noto-sans-gothic", stem: "NotoSansGothic-Regular", android: "noto_sans_gothic_regular" },
];

fs.rmSync(path.join(rootDir, "web/fonts"), { recursive: true, force: true });
fs.rmSync(path.join(rootDir, "Sources/WurdaDesign/Resources/Fonts"), { recursive: true, force: true });
fs.rmSync(path.join(rootDir, "android/src/main/res/font"), { recursive: true, force: true });

for (const f of FONT_FILES) {
  copyFile(`fonts/${f.srcDir}/${f.stem}.woff2`, `web/fonts/${f.stem}.woff2`);
  copyFile(`fonts/${f.srcDir}/${f.stem}.ttf`, `Sources/WurdaDesign/Resources/Fonts/${f.stem}.ttf`);
  copyFile(`fonts/${f.srcDir}/${f.stem}.ttf`, `android/src/main/res/font/${f.android}.ttf`);
}
copyFile("FONT-NOTICES.md", "Sources/WurdaDesign/Resources/FONT-NOTICES.md");

const fontsCss =
  `/* Generated by build/build.mjs from fonts/. Do not edit manually. */\n\n` +
  FONT_FILES.map(
    (f) => `@font-face {
  font-family: "${f.family}";
  font-style: ${f.style};
  font-weight: ${f.weight};
  font-display: swap;
  src: url("./fonts/${f.stem}.woff2") format("woff2");
}`,
  ).join("\n\n") +
  "\n";
writeFile("web/fonts.css", fontsCss);

// 3. Web JS / TS token map
const lightObj = Object.fromEntries(colorEntries.map((c) => [c.name, c.light.toLowerCase()]));
const nightObj = Object.fromEntries(colorEntries.map((c) => [c.name, c.night.toLowerCase()]));
const cssVarObj = Object.fromEntries(colorEntries.map((c) => [c.name, c.cssVar]));
const spaceObj = Object.fromEntries(spaceKeys.map((k) => [k, (lightMap.get(`space.${k}`).$value ?? lightMap.get(`space.${k}`).value).value]));
const radiusObj = Object.fromEntries(radiusKeys.map((k) => [k, (lightMap.get(`radius.${k}`).$value ?? lightMap.get(`radius.${k}`).value).value]));
const layoutObj = Object.fromEntries(layoutKeys.map((k) => [k, (lightMap.get(`layout.${k}`).$value ?? lightMap.get(`layout.${k}`).value).value]));
const fontSizeObj = Object.fromEntries(fontSizeKeys.map((k) => [k, (lightMap.get(`font.size.${k}`).$value ?? lightMap.get(`font.size.${k}`).value).value]));

const webIndexJs = `// Generated by build/build.mjs from tokens/. Do not edit manually.

export const colors = {
  light: ${JSON.stringify(lightObj, null, 2).replace(/\n/g, "\n  ")},
  dark: ${JSON.stringify(nightObj, null, 2).replace(/\n/g, "\n  ")},
};

export const cssVars = ${JSON.stringify(cssVarObj, null, 2)};

export const space = ${JSON.stringify(spaceObj, null, 2)};

export const radius = ${JSON.stringify(radiusObj, null, 2)};

export const layout = ${JSON.stringify(layoutObj, null, 2)};

export const fontSizePx = ${JSON.stringify(fontSizeObj, null, 2)};

/**
 * Normalizes lemma and inflected form text to NFD so Source Serif 4 4.005R
 * shapes precomposed U+01EB and U+01ED via its native GPOS mark-to-base anchors
 * without falling back to a different font family.
 */
export function normalizeLemmaForDisplay(text) {
  return text.normalize("NFD");
}

export const tokens = { colors, cssVars, space, radius, layout, fontSizePx };
export default tokens;
`;
writeFile("web/index.js", webIndexJs);

const colorKeyUnion = colorEntries.map((c) => `  | "${c.name}"`).join("\n");
const webIndexDts = `// Generated by build/build.mjs from tokens/. Do not edit manually.

export type WurdaColorToken =
${colorKeyUnion};

export declare const colors: {
  readonly light: Record<WurdaColorToken, string>;
  readonly dark: Record<WurdaColorToken, string>;
};

export declare const cssVars: Record<WurdaColorToken, string>;
export declare const space: Record<${spaceKeys.map((k) => `"${k}"`).join(" | ")}, number>;
export declare const radius: Record<${radiusKeys.map((k) => `"${k}"`).join(" | ")}, number>;
export declare const layout: Record<${layoutKeys.map((k) => `"${k}"`).join(" | ")}, number>;
export declare const fontSizePx: Record<${fontSizeKeys.map((k) => `"${k}"`).join(" | ")}, number>;

export declare function normalizeLemmaForDisplay(text: string): string;

export declare const tokens: {
  readonly colors: typeof colors;
  readonly cssVars: typeof cssVars;
  readonly space: typeof space;
  readonly radius: typeof radius;
  readonly layout: typeof layout;
  readonly fontSizePx: typeof fontSizePx;
};

export default tokens;
`;
writeFile("web/index.d.ts", webIndexDts);

// 4. Swift Asset Catalog (Colors.xcassets) + WurdaTokens.swift
const xcassetsDir = path.join(rootDir, "Sources/WurdaDesign/Resources/Colors.xcassets");
fs.rmSync(xcassetsDir, { recursive: true, force: true });
writeFile(
  "Sources/WurdaDesign/Resources/Colors.xcassets/Contents.json",
  JSON.stringify({ info: { author: "xcode", version: 1 } }, null, 2) + "\n",
);

for (const c of colorEntries) {
  const contents = {
    colors: [
      {
        color: {
          "color-space": "srgb",
          components: { alpha: "1.000", ...hexToSwiftRgb(c.light) },
        },
        idiom: "universal",
      },
      {
        appearances: [{ appearance: "luminosity", value: "dark" }],
        color: {
          "color-space": "srgb",
          components: { alpha: "1.000", ...hexToSwiftRgb(c.night) },
        },
        idiom: "universal",
      },
    ],
    info: { author: "xcode", version: 1 },
  };
  writeFile(
    `Sources/WurdaDesign/Resources/Colors.xcassets/${c.assetName}.colorset/Contents.json`,
    JSON.stringify(contents, null, 2) + "\n",
  );
}

const swiftColors = colorEntries
  .map(
    (c) =>
      `    public static let ${c.swiftName} = WurdaColorTokenSpec(token: "${c.name}", assetName: "${c.assetName}", lightHex: "${c.light}", darkHex: "${c.night}")`,
  )
  .join("\n");
const swiftAllColors = colorEntries.map((c) => `        ${c.swiftName},`).join("\n");

const swiftTokens = `// Generated by build/build.mjs from tokens/. Do not edit manually.
import CoreGraphics

public struct WurdaColorTokenSpec: Sendable, Hashable {
    public let token: String
    public let assetName: String
    public let lightHex: String
    public let darkHex: String

    public init(token: String, assetName: String, lightHex: String, darkHex: String) {
        self.token = token
        self.assetName = assetName
        self.lightHex = lightHex
        self.darkHex = darkHex
    }
}

public enum WurdaColorTokens {
${swiftColors}

    public static let all: [WurdaColorTokenSpec] = [
${swiftAllColors}
    ]
}

public enum WurdaSpace {
${spaceKeys.map((k) => `    public static let s${k}: CGFloat = ${spaceObj[k]}`).join("\n")}
}

public enum WurdaRadius {
${radiusKeys.map((k) => `    public static let ${toCamel(k)}: CGFloat = ${radiusObj[k]}`).join("\n")}
}

public enum WurdaLayout {
${layoutKeys.map((k) => `    public static let ${toCamel(k)}: CGFloat = ${layoutObj[k]}`).join("\n")}
}

public enum WurdaFontMetrics {
${fontSizeKeys.map((k) => `    public static let ${toCamel(k)}Size: CGFloat = ${fontSizeObj[k]}`).join("\n")}
    public static let runeInlineScale: CGFloat = ${runeInlineScale}
    public static let sectionHeadingTrackingEm: CGFloat = ${lightMap.get("font.tracking.section-heading").$value ?? lightMap.get("font.tracking.section-heading").value}
    public static let runePanelTrackingEm: CGFloat = ${lightMap.get("font.tracking.rune-panel").$value ?? lightMap.get("font.tracking.rune-panel").value}
}
`;
writeFile("Sources/WurdaDesign/Generated/WurdaTokens.swift", swiftTokens);

// 5. Kotlin Compose generated tokens
const kotlinLightLines = colorEntries.map((c) => `    val ${c.kotlinName}: Long = ${hexToKotlinArgb(c.light)}L`).join("\n");
const kotlinDarkLines = colorEntries.map((c) => `    val ${c.kotlinName}: Long = ${hexToKotlinArgb(c.night)}L`).join("\n");
const kotlinMapLines = (side) =>
  colorEntries.map((c) => `        "${c.name}" to ${side}.${c.kotlinName},`).join("\n");

const kotlinTokens = `// Generated by build/build.mjs from tokens/. Do not edit manually.
package net.wurda.design.generated

object WurdaLightColorHex {
${kotlinLightLines}

    val all: Map<String, Long> = mapOf(
${kotlinMapLines("WurdaLightColorHex")}
    )
}

object WurdaDarkColorHex {
${kotlinDarkLines}

    val all: Map<String, Long> = mapOf(
${kotlinMapLines("WurdaDarkColorHex")}
    )
}

object WurdaSpaceDp {
${spaceKeys.map((k) => `    const val s${k}: Int = ${spaceObj[k]}`).join("\n")}
}

object WurdaRadiusDp {
${radiusKeys.map((k) => `    const val ${toCamel(k)}: Int = ${radiusObj[k]}`).join("\n")}
}

object WurdaLayoutDp {
${layoutKeys.map((k) => `    const val ${toCamel(k)}: Int = ${layoutObj[k]}`).join("\n")}
}

object WurdaFontMetricsSp {
${fontSizeKeys.map((k) => `    const val ${toCamel(k)}: Float = ${fontSizeObj[k]}f`).join("\n")}
    const val runeInlineScale: Float = ${runeInlineScale}f
    const val sectionHeadingTrackingEm: Float = ${lightMap.get("font.tracking.section-heading").$value ?? lightMap.get("font.tracking.section-heading").value}f
    const val runePanelTrackingEm: Float = ${lightMap.get("font.tracking.rune-panel").$value ?? lightMap.get("font.tracking.rune-panel").value}f
}
`;
writeFile("android/src/main/kotlin/net/wurda/design/generated/WurdaTokens.kt", kotlinTokens);

// 6. Generated Markdown token reference
const colorTable = colorEntries
  .map(
    (c) =>
      `| \`${c.name}\` | \`${c.light}\` | \`${c.night}\` | \`${c.cssVar}\` | \`WurdaColor.${c.swiftName}\` | \`WurdaColors.${c.kotlinName}\` |`,
  )
  .join("\n");

const fontFamilyTable = ["ui", "lemma", "runic", "gothic"]
  .map((k) => {
    const tok = lightMap.get(`font.family.${k}`);
    const val = (tok.$value ?? tok.value).join(", ");
    return `| \`font.family.${k}\` | ${val} | \`--wurda-font-family-${k}\` |`;
  })
  .join("\n");

const fontWeightTable = ["regular", "medium", "semibold", "bold"]
  .map((k) => {
    const w = lightMap.get(`font.weight.${k}`).$value ?? lightMap.get(`font.weight.${k}`).value;
    return `| \`font.weight.${k}\` | ${w} | \`--wurda-font-weight-${k}\` |`;
  })
  .join("\n");

const trackingTable = ["section-heading", "rune-panel"]
  .map((k) => {
    const t = lightMap.get(`font.tracking.${k}`).$value ?? lightMap.get(`font.tracking.${k}`).value;
    return `| \`font.tracking.${k}\` | ${t}em | \`--wurda-font-tracking-${k}\` | \`WurdaFontMetrics.${toCamel(k)}TrackingEm\` | \`WurdaFontMetricsSp.${toCamel(k)}TrackingEm\` |`;
  })
  .join("\n");

const lineHeightTable = lineHeightKeys
  .map((k) => {
    const lh = lightMap.get(`font.line-height.${k}`).$value ?? lightMap.get(`font.line-height.${k}`).value;
    return `| \`font.line-height.${k}\` | ${lh} | \`--wurda-line-height-${k}\` |`;
  })
  .join("\n");

const sizeTable = fontSizeKeys
  .map((k) => `| \`font.size.${k}\` | ${fontSizeObj[k]} | \`--wurda-font-size-${k}\` (${pxToRem(fontSizeObj[k])}) | \`WurdaFontMetrics.${toCamel(k)}Size\` | \`WurdaFontMetricsSp.${toCamel(k)}\` |`)
  .join("\n");

const spaceTable = spaceKeys
  .map((k) => `| \`space.${k}\` | ${spaceObj[k]} | \`--wurda-space-${k}\` | \`WurdaSpace.s${k}\` | \`WurdaSpaceDp.s${k}\` |`)
  .join("\n");

const radiusTable = radiusKeys
  .map((k) => `| \`radius.${k}\` | ${radiusObj[k]} | \`--wurda-radius-${k}\` | \`WurdaRadius.${toCamel(k)}\` | \`WurdaRadiusDp.${toCamel(k)}\` |`)
  .join("\n");

const layoutTable = layoutKeys
  .map((k) => `| \`layout.${k}\` | ${layoutObj[k]} | \`--wurda-layout-${k}\` | \`WurdaLayout.${toCamel(k)}\` | \`WurdaLayoutDp.${toCamel(k)}\` |`)
  .join("\n");

const docsRef = `<!-- Generated by build/build.mjs from tokens/. Do not edit manually. -->

# Token Reference

This reference is generated directly from the DTCG 2025.10 source files in \`tokens/\`.

## Color Tokens

| Token | Light | Night | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- | --- |
${colorTable}

## Font Families

| Token | Stack | Web CSS |
| --- | --- | --- |
${fontFamilyTable}

## Font Weights

| Token | Weight | Web CSS |
| --- | --- | --- |
${fontWeightTable}

## Font Sizes

Web values are emitted in \`rem\` using a 16 px root font size. iOS uses points with Dynamic Type scaling; Android uses \`sp\`.

| Token | Base size | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
${sizeTable}

## Font Scale

| Token | Value | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
| \`font.scale.rune-inline\` | ${runeInlineScale} | \`--wurda-font-scale-rune-inline\` | \`WurdaFontMetrics.runeInlineScale\` | \`WurdaFontMetricsSp.runeInlineScale\` |

## Letter Spacing (Tracking)

| Token | Value | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
${trackingTable}

## Line Heights

| Token | Value | Web CSS |
| --- | --- | --- |
${lineHeightTable}

## Spacing

| Token | Value | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
${spaceTable}

## Radius

| Token | Value | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
${radiusTable}

## Layout

| Token | Value | Web CSS | Swift | Kotlin |
| --- | --- | --- | --- | --- |
${layoutTable}
`;
writeFile("docs/tokens-reference.md", docsRef);

console.log(`Built ${colorEntries.length} color tokens, ${FONT_FILES.length} font files, and all web/Swift/Kotlin/docs outputs.`);
