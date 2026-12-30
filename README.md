# Relic Values

A standalone Windows reward overlay derived from [TennoScope](https://github.com/Deftera186/tennoscope). It uses the original reward monitor, screen recognition, catalog and price retrieval. The overlay shows Platinum and Ducat values along the top of each reward card.

## Download and run

1. Open [Windows builds](https://github.com/warden3672/tennoscope-relic-overlay/actions/workflows/relic-overlay.yml) and select a successful run on main.
2. Under Artifacts, download **relic-values-portable-windows** and extract the whole ZIP.
3. Run `Relic Values.exe` and select **Enable reward overlay**. Borderless fullscreen is supported.

Microsoft Edge WebView2 Runtime and the English (US) Windows language are required. Catalog and price retrieval need an internet connection. A dash means no Platinum value is available.

## What this build does

It watches for Warframe, reads `EE.log`, captures the screen for OCR and shows public price data. It has no Windows memory reader, inventory sync or account login.

## Updating

There is no auto-updater. Download a newer build from the link above, close the app and replace the old folder.

## Attribution and license

This project is derived from TennoScope by Deftera186 and its contributors, under GPL-3.0-only. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). The original project remains available at the link above.
