# RunePanel

High-contrast ink display panel for runic spellings in both light and night themes.

## Rules

- Never displays runes without their transliteration and script name nearby.
- Always sets **Wurda Runes** first (with **Noto Sans Runic** fallback) and `0.06em` tracking, or a caller-supplied PostScript font name via `runicFontName` (for example, staveless runes).
- Optional status pill and action link (`runePanelLink` from `\.wurdaAccent`, default `color.rune-panel.link`, minimum 44 pt touch target).
- Runes and transliteration remain selectable for copying on iOS and macOS (text selection is omitted on watchOS).

## Tokens

- `color.rune-panel.bg`, `color.rune-panel.fg`, `color.rune-panel.meta`, `color.rune-panel.link`, `color.rune-panel.hover`
- `font.size.rune-panel` (44 desktop / 34 phone), `font.tracking.rune-panel` (`0.06em`), `radius.rune-panel` (14)

## Platform Mapping

- **Web:** `.rune-panel`, `.entry-rune-panel`, `.inscription-rune-panel`
- **iOS:** `RunePanel(runes:transliteration:scriptName:status:actionTitle:action:)` or `RunePanel(runes:transliteration:scriptName:badgeText:badgeTone:actionTitle:action:)`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-rune-panel-light.png`, `../screenshots/ios-rune-panel-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-rune-panel-light.png) | ![iOS night](../screenshots/ios/ios-rune-panel-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
