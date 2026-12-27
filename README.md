# Relic Values

A standalone Windows reward overlay derived from [TennoScope](https://github.com/Deftera186/tennoscope). It uses the original reward monitor, screen recognition, catalog and price retrieval. The overlay shows Platinum and Ducat values along the top of each reward card.

## Download and run

1. Open [Windows builds](https://github.com/warden3672/tennoscope-relic-overlay/actions/workflows/relic-overlay.yml) and select a successful run on main.
2. Under Artifacts, download **relic-values-portable-windows**. Extract both ZIP layers and run **Relic Values.exe** from the extracted folder. Keep the `tesseract` folder beside it. GitHub may require sign-in for artifact downloads.
3. Start Relic Values. On first use, select **Enable reward overlay**. Leave it running while playing Warframe. Reward values appear automatically when the reward screen is recognized.

The app includes its OCR runtime. Windows may download the Microsoft WebView2 runtime if it is missing. Catalog and market price retrieval require an internet connection. Rewards without a Platinum value are left unlabeled. Borderless fullscreen is supported by the original capture path.

## Attribution and license

This project is derived from TennoScope by Deftera186 and its contributors, under GPL-3.0-only. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). The original project remains available at the link above.
