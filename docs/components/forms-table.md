# FormsTable

Case-by-number inflection grid with selectable lemma forms and horizontal scrolling on narrow viewports.

## Rules

- Forms always use **Source Serif 4** regular and remain selectable text on iOS and macOS (text selection is omitted on watchOS).
- Column headers use uppercase tracked muted section-heading styling.
- Scrolls horizontally inside its container instead of overflowing the page on phones.
- VoiceOver combines each row into one spoken line (`Case, Singular forms, Plural forms`).

## Tokens

- `color.text.primary`, `color.text.secondary`, `color.text.muted`, `color.border`
- `font.family.lemma`, `font.size.body`, `font.size.section-heading`

## Platform Mapping

- **Web:** `ParadigmTable` (`.paradigm-scroll`, `.paradigm-table`)
- **iOS:** `FormsTable(rows:singularHeader:pluralHeader:)`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-forms-table-light.png`, `../screenshots/ios-forms-table-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-forms-table-light.png) | ![iOS night](../screenshots/ios/ios-forms-table-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
