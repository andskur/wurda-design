# SectionCard

Primary bordered container for entry sections and secondary asides.

## Rules

- Main cards use `color.bg.card`; aside cards use `color.bg.surface`.
- Optional title uses uppercase tracked `color.text.muted` section-heading styling and heading accessibility traits.

## Tokens

- `color.bg.card`, `color.bg.surface`, `color.border`, `radius.card` (12), `space.5` (20)

## Platform Mapping

- **Web:** `.card`, `.entry-aside .card`, `.section-heading`
- **iOS:** `SectionCard(title:isAside:content:)`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-section-card-light.png`, `../screenshots/ios-section-card-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-section-card-light.png) | ![iOS night](../screenshots/ios/ios-section-card-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
