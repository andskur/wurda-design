# wurda-design

Shared design system tokens, bundled fonts, native theme packages, and documentation for Wurda across web, iOS, and Android.

The code, tokens and generated packages are under the MIT License, see [LICENSE](LICENSE). No packages are published to a registry yet: consume them by git commit as described in [Platform Consumption](docs/platforms.md). `Wurda Runes` is under the MIT License; the four upstream fonts keep their SIL Open Font License 1.1 files under `fonts/<family>/OFL.txt`. All font notices are combined in [`FONT-NOTICES.md`](FONT-NOTICES.md).

## Documentation

- [Principles](docs/principles.md)
- [Tokens and Themes](docs/tokens.md) and generated [Token Reference](docs/tokens-reference.md)
- [Typography](docs/typography.md)
- [Rune and Script Rules](docs/rune-and-script-rules.md)
- [Platform Consumption and Material 3 Mapping](docs/platforms.md)
- [Fonts and Licences](docs/fonts-and-licences.md)
- Component specs:
  [LabelPill](docs/components/label-pill.md),
  [RunePanel](docs/components/rune-panel.md),
  [HeadwordHeader](docs/components/headword-header.md),
  [FormsTable](docs/components/forms-table.md),
  [ResultRow](docs/components/result-row.md),
  [DescendantsTree](docs/components/descendants-tree.md),
  [RuneKeyboard](docs/components/rune-keyboard.md),
  [SectionCard](docs/components/section-card.md),
  [SearchField](docs/components/search-field.md),
  [Buttons](docs/components/buttons.md),
  [Navigation](docs/components/navigation.md)

## Layout

- `tokens/`: W3C Design Tokens (DTCG 2025.10) source files (`base/` for light colors, typography, and metrics; `themes/night.json` for night overrides).
- `fonts/`: Bundled font families (`wurda-runes` drawn for Wurda under MIT; unmodified upstream releases for Inter, Source Serif 4, Noto Sans Runic, and Noto Sans Gothic with `OFL.txt`) and `fonts/SOURCES.md`.
- `build/`: Style Dictionary configuration, DTCG validation, font glyph checks, WCAG contrast check, and `build/contrast-report.md`.
- `web/`: Generated `@wurda/design` web package (`tokens.css`, `fonts.css`, `fonts/`, `index.js`, `index.d.ts`).
- `Sources/WurdaDesign/`: Generated Swift Asset Catalog (`Colors.xcassets`), bundled TTF fonts, `FONT-NOTICES.md`, and `WurdaTokens.swift`.
- `android/src/main/`: Generated Kotlin token constants (`WurdaTokens.kt`), Material 3 Compose theme (`WurdaTheme`), and Android font resources (`res/font/`).
- `docs/`: Design system specification, generated token reference, component docs, and light/night screenshots.

## Commands

```sh
npm ci
npm run validate   # Validate DTCG 2025.10 tokens and bundled font glyph coverage
npm run contrast   # Verify every text pair meets WCAG 4.5:1 in light and night
npm run build      # Regenerate all committed outputs
```

Generated outputs are committed. CI rebuilds and fails if any output differs from the committed files.
