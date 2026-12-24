# LabelPill

Displays whether a word or runic spelling is **attested** or **reconstructed**.

## Rules

- Always shows the word (`attested`, `reconstructed`, `known`, `new`, or `guessed`), never colour alone.
- Uses green tokens for attested, ochre tokens for reconstructed/known/new, and neutral hover tokens for guessed in both themes.
- VoiceOver announces `Status: <text>`.

## Tokens

- Attested: `color.label.attested.bg`, `color.label.attested.fg`
- Reconstructed: `color.label.reconstructed.bg`, `color.label.reconstructed.fg`
- Typography: `label` (12 semibold), `radius.pill`

## Platform Mapping

- **Web:** `LabelPill` (`.pill`, `.pill-attested`, `.pill-reconstructed`)
- **iOS:** `LabelPill(.attested)` / `LabelPill(.reconstructed)` / `LabelPill(nameStatus:)` in `WurdaDesignUI`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-label-pill-light.png`, `../screenshots/ios-label-pill-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-label-pill-light.png) | ![iOS night](../screenshots/ios/ios-label-pill-dark.png) |
| Web | ![Web light](../screenshots/web/entry-harjaz-light.png) | ![Web night](../screenshots/web/entry-harjaz-dark.png) |
