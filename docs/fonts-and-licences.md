# Fonts and Licences

All four font families are sourced from their upstream projects' official GitHub releases and stored unmodified with zero subsetting. None are loaded from a CDN.

| Family | Version | Upstream release | Licence |
| --- | --- | --- | --- |
| Inter | `v4.1` | https://github.com/rsms/inter/releases/tag/v4.1 | SIL OFL 1.1 |
| Source Serif 4 | `4.005R` | https://github.com/adobe-fonts/source-serif/releases/tag/4.005R | SIL OFL 1.1 |
| Noto Sans Runic | `NotoSansRunic-v2.002` | https://github.com/notofonts/runic/releases/tag/NotoSansRunic-v2.002 | SIL OFL 1.1 |
| Noto Sans Gothic | `NotoSansGothic-v2.001` | https://github.com/notofonts/gothic/releases/tag/NotoSansGothic-v2.001 | SIL OFL 1.1 |

Exact release assets, lossless WOFF2 conversion commands for Noto Sans Runic and Noto Sans Gothic, and SHA-256 checksums are recorded in [`../fonts/SOURCES.md`](../fonts/SOURCES.md).

Each family keeps its own `OFL.txt` file next to the fonts under `fonts/<family>/`. Apps must ship [`../FONT-NOTICES.md`](../FONT-NOTICES.md) (or include its contents in their notices screen). The Swift package also bundles `FONT-NOTICES.md` inside `Sources/WurdaDesign/Resources/`.
