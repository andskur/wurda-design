# wurda-design

Shared design system tokens, bundled fonts, and native theme packages for Wurda across web, iOS, and Android.

Status: private pre-release. No packages are published yet, and there is no code licence file until launch. Bundled fonts keep their SIL Open Font License 1.1 files under `fonts/<family>/OFL.txt` and are combined in [`FONT-NOTICES.md`](FONT-NOTICES.md).

## Layout

- `tokens/`: W3C Design Tokens (DTCG 2025.10) source files (`base/` for light colors, typography, and metrics; `themes/night.json` for night overrides).
- `fonts/`: Unmodified upstream font releases (Inter, Source Serif 4, Noto Sans Runic, Noto Sans Gothic) with `OFL.txt` and `fonts/SOURCES.md`.
- `build/`: Style Dictionary configuration, DTCG validation, font glyph checks, WCAG contrast check, and `build/contrast-report.md`.
- `web/`: Generated `@wurda/design` web package (`tokens.css`, `fonts.css`, `fonts/`, `index.js`, `index.d.ts`).
- `Sources/WurdaDesign/`: Generated Swift Asset Catalog (`Colors.xcassets`), bundled TTF fonts, `FONT-NOTICES.md`, and `WurdaTokens.swift`.
- `android/src/main/`: Generated Kotlin token constants (`WurdaTokens.kt`) and Android font resources (`res/font/`).
- `docs/`: Generated token reference (`docs/tokens-reference.md`).

## Commands

```sh
npm ci
npm run validate   # Validate DTCG 2025.10 tokens and bundled font glyph coverage
npm run contrast   # Verify every text pair meets WCAG 4.5:1 in light and night
npm run build      # Regenerate all committed outputs
```

Generated outputs are committed. CI rebuilds and fails if any output differs from the committed files.
