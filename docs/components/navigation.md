# Navigation

Web uses top navigation pills inside the header bar. Phones use a native bottom tab bar with five tabs: **Search**, **Runes**, **Verse**, **Saved**, and **More**.

## Rules

- Active pill on web uses `color.nav.active.bg` and `color.nav.active.fg`; hover uses `color.bg.hover`.
- Native iOS tab bar and navigation bar are configured by `WurdaNavigationAppearance.apply(accent:)` (defaulting to `WurdaAccent.red`) using `color.bg.surface`, `color.border`, the active accent color, and `color.text.muted`.
- Icons are SF Symbols on iOS (`magnifyingglass`, `character.textbox`, `text.alignleft`, `bookmark`, `ellipsis.circle`) and Material Symbols on Android.

## Platform Mapping

- **Web:** `.site-header`, `.nav-pills`, `.nav-pill`, `.nav-pill.active`
- **iOS:** `WurdaTab`, `WurdaNavigationAppearance.apply(accent:)`

## Screenshots

- Web (light / night): `../screenshots/web-search-light.png`, `../screenshots/web-search-night.png`
- iOS (light / night): `../screenshots/ios-gallery-light.png`, `../screenshots/ios-gallery-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-gallery-light.png) | ![iOS night](../screenshots/ios/ios-gallery-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
