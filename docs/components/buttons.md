# Button Styles

Three button styles cover primary actions, secondary actions, and inline text links.

## Variants

- **Primary:** `accent` fill from `\.wurdaAccent` (default `color.accent`) with `onAccent` text; pressed/hover uses `accentHover`.
- **Secondary:** `color.bg.surface` fill, `color.border` outline, `color.text.primary` text; pressed/hover uses `color.bg.hover`.
- **Plain:** transparent background with `accent` text from `\.wurdaAccent` (default `color.accent`); pressed/hover uses `accentHover`.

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
