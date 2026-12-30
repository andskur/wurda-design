# RuneKey and RuneKeyboardGrid

Interactive runic input keyboard displaying each rune alongside its transliteration letter.

## Rules

- Every key is at least **44 pt** tall (`layout.min-touch-target`).
- Always shows the script name as a section heading above the grid so script context and transliteration stay nearby.
- Uses **Wurda Runes** first (with **Noto Sans Runic** fallback) explicitly on every key glyph.
- VoiceOver announces `<script name> rune <letter>`.

## Tokens

- `color.bg.surface`, `color.border`, `color.text.primary`, `color.text.muted`
- `radius.nav-pill` (8), `layout.min-touch-target` (44)

## Platform Mapping

- **Web:** `.palette-grid`, `.palette-btn`
- **iOS:** `RuneKey(rune:letter:scriptName:action:)` and `RuneKeyboardGrid(scriptName:keys:columns:onKeyTap:)`

## Screenshots

- Web (light / night): `../screenshots/web-runes-light.png`, `../screenshots/web-runes-night.png`
- iOS (light / night): `../screenshots/ios-rune-keyboard-light.png`, `../screenshots/ios-rune-keyboard-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-rune-keyboard-light.png) | ![iOS night](../screenshots/ios/ios-rune-keyboard-dark.png) |
| Web | ![Web light](../screenshots/web/runes-light.png) | ![Web night](../screenshots/web/runes-dark.png) |
