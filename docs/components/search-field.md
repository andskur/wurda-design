# SearchField

Native text input styled with Wurda surface, border, and clear affordance tokens.

## Rules

- At least 44 pt tall (48 pt default on iOS, 52 px on web search hero).
- Uses native SF Symbol `magnifyingglass` and `xmark.circle.fill` on iOS.
- Clear button keeps a 44 x 44 pt touch target and an explicit `Clear search` VoiceOver label.

## Tokens

- `color.bg.card`, `color.text.primary`, `color.text.muted`, `color.focus`
- `radius.control` (10), `layout.min-touch-target` (44)

## Platform Mapping

- **Web:** `.search-input`, `.entry-lookup-input`
- **iOS:** `SearchField(text:prompt:onSubmit:)`

## Screenshots

- Web (light / night): `../screenshots/web-search-light.png`, `../screenshots/web-search-night.png`
- iOS (light / night): `../screenshots/ios-search-field-light.png`, `../screenshots/ios-search-field-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-search-field-light.png) | ![iOS night](../screenshots/ios/ios-search-field-dark.png) |
| Web | ![Web light](../screenshots/web/search-light.png) | ![Web night](../screenshots/web/search-dark.png) |
