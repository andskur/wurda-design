# Button Styles

Three button styles cover primary actions, secondary actions, and inline text links.

## Variants

- **Primary:** `color.accent` fill with `color.on-accent` text; pressed/hover uses `color.accent.hover`.
- **Secondary:** `color.bg.surface` fill, `color.border` outline, `color.text.primary` text; pressed/hover uses `color.bg.hover`.
- **Plain:** transparent background with `color.accent` text; pressed/hover uses `color.accent.hover`.

All styles enforce a minimum height of **44 pt** on touch devices.

## Platform Mapping

- **Web:** `.btn-primary`, `.btn-secondary`, `.link-btn`
- **iOS:** `WurdaPrimaryButtonStyle`, `WurdaSecondaryButtonStyle`, `WurdaPlainButtonStyle`

## Screenshots

- Web (light / night): `../screenshots/web-search-light.png`, `../screenshots/web-search-night.png`
- iOS (light / night): `../screenshots/ios-buttons-light.png`, `../screenshots/ios-buttons-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-buttons-light.png) | ![iOS night](../screenshots/ios/ios-buttons-dark.png) |
| Web | ![Web light](../screenshots/web/search-light.png) | ![Web night](../screenshots/web/search-dark.png) |
