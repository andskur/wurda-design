# Build Notes

## DTCG 2025.10 and Theme Modes

Style Dictionary `5.8.1` supports DTCG v2025.10 value formats (`$type`, `$value`, `$root`, color objects with `colorSpace`/`components`/`hex`, and dimension objects with `value`/`unit`), and enables them with `usesDtcg: true`.

It does not yet support the DTCG 2025.10 Resolver Module (`.resolver.json` modifier documents). Because of that, the tokens use a base set plus a night override set and `build/build.mjs` runs Style Dictionary twice:

1. `tokens/base/*.json` produces the light theme and shared metrics (`font`, `space`, `radius`, `layout`).
2. `tokens/base/*.json` overlaid with `tokens/themes/night.json` produces the night theme.

## Derived Tokens

- `color.rune-panel.hover` (`#33312C` light, `#2A2925` night) captures the existing dark rune-panel button hover surface from `wurda-web` (`#33312c`) and maps its night equivalent to `color.bg.hover`. Contrast with `color.rune-panel.fg` (`#F6F4EF`) is verified in `build/contrast-report.md`.
- `color.nav.active.bg` aliases `{color.text.primary}` and `color.nav.active.fg` aliases `{color.bg.page}` in both themes.
- `color.focus` aliases `{color.accent}` in both themes.

## Commands

- `npm run validate`: validates DTCG structure, required tokens, hex format, alias resolution, and bundled font glyph coverage.
- `npm run contrast`: checks WCAG 2.1 contrast for every text pair in both themes, writes `build/contrast-report.md`, and fails below `4.5:1`.
- `npm run build`: regenerates all committed outputs under `web/`, `Sources/WurdaDesign/`, `android/src/main/`, and `docs/tokens-reference.md`.
