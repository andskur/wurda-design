# Typography

All five typefaces are bundled locally. Sizes scale with the reader's setting: `rem` on web (16 px base), Dynamic Type on iOS (`Font.custom(_:size:relativeTo:)` / `@ScaledMetric`), and `sp` on Android.

## Font Families and Weights

| Role | Family | Weights shipped |
| --- | --- | --- |
| `ui` | Inter | 400, 500, 600, 700 |
| `lemma` | Source Serif 4 | 400, 600, 400 italic |
| `runic` | Wurda Runes, Noto Sans Runic | 400, 700 (Wurda Runes); 400 (Noto Sans Runic fallback) |
| `gothic` | Noto Sans Gothic | 400 |

## Type Scale

| Style | Size (desktop / phone) | Weight | Notes |
| --- | --- | --- | --- |
| Headword | 52 / 36 | 600 (semibold) | Source Serif 4, line height 1.05 |
| Title | 28 | 700 (bold) | Inter, line height 1.15 |
| Heading | 20 | 600 (semibold) | Inter, line height 1.25 |
| Lemma in lists | 20 | 600 (semibold) | Source Serif 4, line height 1.25 |
| Body | 16 | 400 | Inter, line height 1.5 |
| Small | 13 | 400 | Inter, line height 1.4 |
| Label | 12 | 600 (semibold) | Inter, line height 1.4 |
| Section heading | 13 | 600 (semibold) | Inter, uppercase, 0.08em tracking, `color.text.muted` |
| Rune panel | 44 / 34 | 400 | Wurda Runes (fallback Noto Sans Runic), 0.06em tracking, line height 1.15 |
| Rune inline | 1.1x surrounding text | 400 | Wurda Runes (fallback Noto Sans Runic) set explicitly |
