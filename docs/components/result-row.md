# ResultRow

Compact search result item showing lemma, gloss, part of speech line, and attestation status pill.

## Rules

- Lemma uses **Source Serif 4** semibold (`lemma-list`, 20).
- Always displays `LabelPill` on the trailing edge.
- Minimum height is 44 pt for comfortable touch targets.
- VoiceOver reads the row as a single combined element.

## Tokens

- `color.text.primary`, `color.text.muted`, `color.border`, `color.bg.surface` (hover)
- `font.size.lemma-list` (20), `font.size.body` (16), `font.size.small` (13)

## Platform Mapping

- **Web:** `.search-hit-row`
- **iOS:** `ResultRow(lemma:gloss:partOfSpeech:status:)`

## Screenshots

- Web (light / night): `../screenshots/web-search-light.png`, `../screenshots/web-search-night.png`
- iOS (light / night): `../screenshots/ios-result-row-light.png`, `../screenshots/ios-result-row-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-result-row-light.png) | ![iOS night](../screenshots/ios/ios-result-row-dark.png) |
| Web | ![Web light](../screenshots/web/search-light.png) | ![Web night](../screenshots/web/search-dark.png) |
