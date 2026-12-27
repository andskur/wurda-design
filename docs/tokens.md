# Tokens and Themes

Wurda design tokens are authored in the W3C Design Tokens format (**DTCG 2025.10**) under `tokens/`.

- `tokens/base/color.json`: semantic colours for the light theme.
- `tokens/themes/night.json`: semantic colour overrides for the night theme.
- `tokens/base/typography.json`: font families, weights, sizes, tracking, line heights, and inline rune scale.
- `tokens/base/metrics.json`: spacing, radii, and layout dimensions.

## Generated Reference

See the generated token table in [`tokens-reference.md`](tokens-reference.md), which is rebuilt by `npm run build` and checked in CI so it never drifts.

## Theme Switching

- **Web:** `web/tokens.css` defines light tokens in `:root` and `[data-theme="light"]`, night tokens under `@media (prefers-color-scheme: dark)` (unless `[data-theme="light"]` is set) and `[data-theme="dark"]`, and sets `color-scheme: light dark`.
- **iOS, macOS, watchOS:** `Sources/WurdaDesign/Resources/Colors.xcassets` stores universal light and dark sRGB appearances for every colour token.
- **Android:** `WurdaLightColors` and `WurdaDarkColors` map into Material 3 light and dark colour schemes inside `WurdaTheme`.

## Contrast Gate

`npm run contrast` evaluates all 31 semantic text pairs in both themes against WCAG 2.1 **4.5:1** and writes `build/contrast-report.md`:

- Lowest light ratio: **4.61:1** (`color.text.muted` on `color.bg.hover`).
- Lowest night ratio: **4.95:1** (`color.text.muted` on `color.bg.hover`).

## Derived Tokens

- `color.rune-panel.hover` (`#33312C` light, `#2A2925` night) captures the dark hover surface for controls inside rune panels (`11.82:1` light and `13.25:1` night against `color.rune-panel.fg`, `7.81:1` and `8.76:1` against `color.rune-panel.meta`, `7.50:1` and `8.41:1` against `color.rune-panel.link`).
- `color.nav.active.bg` aliases `color.text.primary` and `color.nav.active.fg` aliases `color.bg.page` in both themes.
- `color.focus` aliases `color.accent` in both themes.

## Configurable Accent (SwiftUI)

Apps can override the accent palette through the SwiftUI environment using `.wurdaAccent(_:)`:

- `WurdaAccent.red` (default): uses the asset-catalog red tokens (`#9A3324` light, `#E08A72` dark) with unchanged appearance.
- `WurdaAccent.blue`: uses blue shades verified against WCAG 2.1 AA in both themes:
  - Light: accent `#1F5673`, hover `#153D52`, on-accent `#FFFFFF`, rune panel link `#A9CFE3`, focus `#1F5673`.
  - Dark: accent `#8DBBD6`, hover `#A9CFE3`, on-accent `#161513`, rune panel link `#A9CFE3`, focus `#8DBBD6`.

On watchOS, `WurdaAccent` exposes dark-mode sRGB colors directly (`darkAccent`, `darkAccentHover`, `darkOnAccent`, `darkRunePanelLink`, `darkFocus`).
