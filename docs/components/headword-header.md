# HeadwordHeader

Displays the entry lemma, its status pill, and its grammatical class line.

## Rules

- Automatically shows a leading asterisk (`*`) when status is `reconstructed`.
- Always pairs the headword with a `LabelPill`.
- Uses **Source Serif 4** semibold (52 desktop / 36 phone), selectable on iOS and macOS (text selection is omitted on watchOS), marked as a heading for accessibility.

## Tokens

- `color.text.primary`, `color.text.secondary`
- `font.size.headword` (52), `font.size.headword-compact` (36)

## Platform Mapping

- **Web:** `.entry-hero-left`, `.entry-headword`, `.entry-class-line`
- **iOS:** `HeadwordHeader(lemma:status:classLine:)`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-headword-header-light.png`, `../screenshots/ios-headword-header-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-headword-header-light.png) | ![iOS night](../screenshots/ios/ios-headword-header-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
