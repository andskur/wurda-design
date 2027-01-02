# Platform Consumption

No packages are published to npm, Maven, or CocoaPods during pre-release. Consumers pin commits or check out the private repository directly.

## Web (`@wurda/design`)

Add the package in `package.json` pinned to a full commit SHA:

```json
{
  "dependencies": {
    "@wurda/design": "git+ssh://git@github.com/wurdanet/wurda-design.git#<commit-sha>"
  }
}
```

Import the generated CSS files before application stylesheets in `src/main.tsx`:

```ts
import "@wurda/design/fonts.css";
import "@wurda/design/tokens.css";
```

Typed token values and CSS variable names are also exported from `@wurda/design`.

## iOS, macOS, and watchOS (Swift Package Manager)

Add `https://github.com/wurdanet/wurda-design.git` pinned to a commit revision in `Package.swift` or Xcode.

- Import `WurdaDesign` for `WurdaColor`, `WurdaFonts`, `WurdaTypography`, `WurdaSpace`, `WurdaRadius`, and `WurdaLayout`.
- Import `WurdaDesignUI` for the SwiftUI components and `WurdaNavigationAppearance`.
- Call `WurdaFonts.registerAll()` and `WurdaNavigationAppearance.apply()` at app startup. Typography helpers also register fonts lazily on first use.

Supported minimums: iOS 17, macOS 14, watchOS 10. `WurdaDesignUI` builds on watchOS 10 and later; text selection is enabled on iOS and macOS only.

## Android (Gradle Composite Build)

Check out `wurda-design` alongside the Android app repository (pinned to a commit SHA in CI), then include the `android/` directory as a composite build in the app's `settings.gradle.kts`:

```kotlin
includeBuild("../wurda-design/android") {
    dependencySubstitution {
        substitute(module("net.wurda:design")).using(project(":"))
    }
}
```

Add `implementation("net.wurda:design")` in the app module's `build.gradle.kts`, then wrap the root UI in `WurdaTheme { ... }`. Namespace is `net.wurda.design`, minimum SDK is 26.

## Material 3 Colour Scheme Mapping

| Material 3 role | Wurda token | Light | Night |
| --- | --- | --- | --- |
| `primary` | `color.accent` | `#9A3324` | `#E08A72` |
| `onPrimary` | `color.on-accent` | `#FFFFFF` | `#161513` |
| `primaryContainer` | `color.accent.hover` | `#6E2318` | `#F0A994` |
| `onPrimaryContainer` | `color.on-accent` | `#FFFFFF` | `#161513` |
| `secondary` | `color.label.attested.fg` | `#1E5631` | `#9ED3AE` |
| `onSecondary` | `color.bg.card` (light) / `color.bg.page` (night) | `#FFFFFF` | `#161513` |
| `secondaryContainer` | `color.label.attested.bg` | `#E3EFE6` | `#1F3326` |
| `onSecondaryContainer` | `color.label.attested.fg` | `#1E5631` | `#9ED3AE` |
| `tertiary` | `color.label.reconstructed.fg` | `#6E4A12` | `#E8C98F` |
| `onTertiary` | `color.bg.card` (light) / `color.bg.page` (night) | `#FFFFFF` | `#161513` |
| `tertiaryContainer` | `color.label.reconstructed.bg` | `#EFE6D8` | `#3A2F1C` |
| `onTertiaryContainer` | `color.label.reconstructed.fg` | `#6E4A12` | `#E8C98F` |
| `background` | `color.bg.page` | `#F6F4EF` | `#161513` |
| `onBackground` | `color.text.primary` | `#1E1D1A` | `#EFEBE3` |
| `surface` | `color.bg.card` | `#FFFFFF` | `#201F1C` |
| `onSurface` | `color.text.primary` | `#1E1D1A` | `#EFEBE3` |
| `surfaceVariant` | `color.bg.surface` | `#FBFAF7` | `#1B1A17` |
| `onSurfaceVariant` | `color.text.secondary` | `#57534A` | `#BDB6A8` |
| `outline` / `outlineVariant` | `color.border` | `#E2DDD3` | `#34322D` |
| `inverseSurface` | `color.nav.active.bg` | `#1E1D1A` | `#EFEBE3` |
| `inverseOnSurface` | `color.nav.active.fg` | `#F6F4EF` | `#161513` |
| `inversePrimary` | `color.rune-panel.link` | `#F0B8A8` | `#F0B8A8` |
| `error` | `color.accent` | `#9A3324` | `#E08A72` |
| `onError` | `color.on-accent` | `#FFFFFF` | `#161513` |
