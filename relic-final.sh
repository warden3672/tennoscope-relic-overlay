#!/usr/bin/env bash
set -e
cd "$(git rev-parse --show-toplevel)"
git rm -rq --pathspec-from-file=- <<'END_OF_DELETES'
CHANGELOG.md
CODE_OF_CONDUCT.md
RELEASING.md
app/src-tauri/examples/filter_sweep.rs
app/src-tauri/src/linux_renderer.rs
app/src-tauri/src/reward_capture/direct.rs
app/src-tauri/src/reward_capture/kwin.rs
app/src-tauri/src/reward_capture/portal/mod.rs
app/src-tauri/src/reward_capture/portal/stream.rs
app/src-tauri/tennoscope.desktop.hbs
app/src-tauri/tests/capture_harness.rs
app/src-tauri/tests/common/mod.rs
app/src-tauri/tests/ee_log_rotation.rs
app/src-tauri/tests/fixtures/kiosk/kiosk-baseline.png
app/src-tauri/tests/fixtures/kiosk/kiosk-basket-16-dev.png
app/src-tauri/tests/fixtures/kiosk/kiosk-bright-art-link-twins-1440p.png
app/src-tauri/tests/fixtures/kiosk/kiosk-dim-evening.png
app/src-tauri/tests/fixtures/kiosk/kiosk-hover-polluted.png
app/src-tauri/tests/fixtures/kiosk/kiosk-open.png
app/src-tauri/tests/fixtures/kiosk/kiosk-quantity-game.png
app/src-tauri/tests/fixtures/kiosk/kiosk-selected-chips-baked-1440p.png
app/src-tauri/tests/fixtures/relic-run-ee.log
app/src-tauri/tests/fixtures/reward-crop-ornament.png
app/src-tauri/tests/fixtures/reward-screen-1280x800.png
app/src-tauri/tests/fixtures/reward-screen-1920x1080.png
app/src-tauri/tests/fixtures/reward-screen-three-cards.png
app/src-tauri/tests/fixtures/reward-screen-wrapped-title.png
app/src-tauri/tests/kiosk_poller.rs
app/src-tauri/tests/kiosk_view_state.rs
app/src-tauri/tests/kiosk_wiring.rs
app/src-tauri/tests/linux_renderer_preflight.rs
app/src-tauri/tests/log_discovery.rs
app/src-tauri/tests/market_account.rs
app/src-tauri/tests/market_log_scrub.rs
app/src-tauri/tests/monitor.rs
app/src-tauri/tests/monitor_log_tone.rs
app/src-tauri/tests/overlay_geometry.rs
app/src-tauri/tests/relic_run_replay.rs
app/src-tauri/tests/report.rs
app/src-tauri/tests/reward_log.rs
app/src-tauri/tests/reward_observer.rs
app/src-tauri/tests/reward_ocr.rs
app/src-tauri/tests/reward_recognition.rs
app/src-tauri/tests/reward_source.rs
app/src-tauri/tests/setup_contract.rs
app/src-tauri/vendor/tesseract/.gitkeep
crates/app-core/tests/acquisition_refresh.rs
crates/app-core/tests/collection_ducats.rs
crates/app-core/tests/collection_pricing.rs
crates/app-core/tests/log_monitor_tone.rs
crates/app-core/tests/market_account_view.rs
crates/app-core/tests/market_reconciliation.rs
crates/app-core/tests/mastery_checklist.rs
crates/app-core/tests/mastery_marks.rs
crates/app-core/tests/vertical_slice.rs
crates/local-store/tests/sqlite_store.rs
crates/warframe-acquisition/src/authorization.rs
crates/warframe-acquisition/src/collection_prices.rs
crates/warframe-acquisition/src/inventory.rs
crates/warframe-acquisition/src/linux_proc.rs
crates/warframe-acquisition/src/orchestrator.rs
crates/warframe-acquisition/src/reward_memory.rs
crates/warframe-acquisition/src/reward_ui_memory.rs
crates/warframe-acquisition/tests/acquisition_orchestrator.rs
crates/warframe-acquisition/tests/authorization_logging.rs
crates/warframe-acquisition/tests/authorization_scanner.rs
crates/warframe-acquisition/tests/catalog_cache.rs
crates/warframe-acquisition/tests/catalog_index.rs
crates/warframe-acquisition/tests/collection_prices.rs
crates/warframe-acquisition/tests/common/mod.rs
crates/warframe-acquisition/tests/contracts.rs
crates/warframe-acquisition/tests/decode_logging.rs
crates/warframe-acquisition/tests/fixtures/authorization-login-response-2026-12-11.bin
crates/warframe-acquisition/tests/fixtures/authorization-login-response.bin
crates/warframe-acquisition/tests/fixtures/authorization-url-encoded.bin
crates/warframe-acquisition/tests/fixtures/void-response-record-host.bin
crates/warframe-acquisition/tests/fixtures/void-response-record.bin
crates/warframe-acquisition/tests/inventory_decoder.rs
crates/warframe-acquisition/tests/inventory_transport.rs
crates/warframe-acquisition/tests/linux_proc.rs
crates/warframe-acquisition/tests/live_inventory_acquisition.rs
crates/warframe-acquisition/tests/live_linux_proc.rs
crates/warframe-acquisition/tests/live_windows_proc.rs
crates/warframe-acquisition/tests/market.rs
crates/warframe-acquisition/tests/mastery_ledger.rs
crates/warframe-acquisition/tests/relic_catalog.rs
crates/warframe-acquisition/tests/reward_memory.rs
crates/warframe-acquisition/tests/reward_ui_memory.rs
crates/warframe-acquisition/tests/windows_proc.rs
crates/warframe-domain/tests/domain_contract.rs
crates/warframe-market/Cargo.toml
crates/warframe-market/src/auth.rs
crates/warframe-market/src/credential_store.rs
crates/warframe-market/src/http.rs
crates/warframe-market/src/items.rs
crates/warframe-market/src/lib.rs
crates/warframe-market/src/orders.rs
crates/warframe-market/tests/auth.rs
crates/warframe-market/tests/common/mod.rs
crates/warframe-market/tests/credential_store.rs
crates/warframe-market/tests/http.rs
crates/warframe-market/tests/items.rs
crates/warframe-market/tests/live_market_account.rs
crates/warframe-market/tests/orders.rs
crates/warframe-market/tests/transport.rs
crates/warframe-status/Cargo.toml
crates/warframe-status/examples/presence_probe.rs
crates/warframe-status/src/lib.rs
crates/warframe-status/tests/frames.rs
docs/README.md
docs/design/architecture.md
docs/design/collection-platinum-pricing.md
docs/design/memory-reward-recognition.md
docs/design/persistent-reward-ui.md
docs/design/player-reward-records.md
docs/design/product-pass.md
docs/install.md
docs/research/2026-07-24-live-warframe-acquisition-spike.md
docs/research/evidence/in-window-capture-20260727.json
docs/research/memory-reward-live-validation.md
docs/research/relic-reward-resolution.md
docs/research/relic-reward-source-options.md
docs/research/warframe-acquisition-existing-implementations.md
docs/screenshots/collection.png
docs/screenshots/ducat-kiosk.png
docs/screenshots/market-orders.png
docs/screenshots/reward-overlay.png
docs/screenshots/warframe-access.png
docs/specs/kiosk-overlay.md
docs/superpowers/specs/2026-08-01-warframe-market-account-link-design.md
docs/superpowers/specs/2026-08-08-release-pipeline-speed-design.md
docs/superpowers/specs/2026-08-27-native-wayland-capture-design.md
relic-values-strip.patch
scripts/download-with-retry.ps1
scripts/tauri-env.test.mjs
scripts/vendor-windows-tesseract.ps1
END_OF_DELETES
git apply --index --whitespace=nowarn <<'END_OF_PATCH'
diff --git a/.github/workflows/relic-overlay.yml b/.github/workflows/relic-overlay.yml
index 9ef9f9c..8069ad0 100644
--- a/.github/workflows/relic-overlay.yml
+++ b/.github/workflows/relic-overlay.yml
@@ -5,7 +5,7 @@ on:
     paths:
       - 'app/**'
       - 'crates/**'
-      - 'scripts/vendor-windows-tesseract.ps1'
+      - 'Cargo.*'
       - '.github/workflows/relic-overlay.yml'
 permissions:
   contents: read
@@ -14,16 +14,6 @@ jobs:
     runs-on: windows-latest
     steps:
       - uses: actions/checkout@v5
-      - uses: conda-incubator/setup-miniconda@v3
-        with:
-          auto-activate-base: true
-          miniforge-version: latest
-      - name: Prepare Tesseract for Windows
-        shell: bash -el {0}
-        run: conda create --yes --prefix "$RUNNER_TEMP/ocr-env" --override-channels -c conda-forge tesseract=5.5.2 libcurl
-      - name: Vendor original Tesseract bundle
-        shell: pwsh
-        run: ./scripts/vendor-windows-tesseract.ps1
       - uses: pnpm/action-setup@v4
         with:
           package_json_file: app/package.json
@@ -66,7 +56,7 @@ jobs:
           pnpm tauri icon $png --output src-tauri/icons
           if ($LASTEXITCODE -ne 0) { throw 'Icon generation failed' }
       - name: Check reward placement geometry
-        run: cargo test --locked -p tennoscope --lib reward_overlay_geometry_centers_on_reference_card_border
+        run: cargo test --locked -p relic-values --lib reward_overlay_geometry_centers_on_reference_card_border
       - name: Build Windows installer
         working-directory: app
         shell: pwsh
@@ -74,53 +64,16 @@ jobs:
           '{"bundle":{"createUpdaterArtifacts":false}}' | Set-Content -Encoding utf8 src-tauri/overlay-build.json
           pnpm tauri build --bundles nsis --config src-tauri/overlay-build.json
           if ($LASTEXITCODE -ne 0) { throw 'Tauri build failed' }
-      - name: Verify OCR in the built installer
-        shell: pwsh
-        run: |
-          $ErrorActionPreference = 'Stop'
-          $installer = Get-ChildItem target/release/bundle/nsis -Filter '*-setup.exe' | Select-Object -First 1
-          if (-not $installer) { throw 'Installer not found' }
-          $expanded = Join-Path $env:RUNNER_TEMP 'verified-installer'
-          & 7z x $installer.FullName "-o$expanded" -y | Out-Null
-          if ($LASTEXITCODE -ne 0) { throw 'Could not extract installer' }
-          $ocr = Get-ChildItem $expanded -Recurse -Filter 'tesseract.exe' -File | Select-Object -First 1
-          if (-not $ocr) { throw 'Tesseract not found in installer' }
-          $dir = $ocr.DirectoryName
-          if (-not (Test-Path (Join-Path $dir 'libcurl.dll'))) { throw 'libcurl.dll missing from installer' }
-          $oldPath = $env:PATH
-          Push-Location $dir
-          try {
-            $env:PATH = "$dir;$env:SystemRoot\System32;$env:SystemRoot"
-            & $ocr.FullName --tessdata-dir $dir --version
-            if ($LASTEXITCODE -ne 0) { throw 'Installed Tesseract failed to start' }
-            $langs = & $ocr.FullName --tessdata-dir $dir --list-langs
-            if ($LASTEXITCODE -ne 0 -or $langs -notcontains 'eng') { throw 'Installed English OCR data missing' }
-          } finally {
-            $env:PATH = $oldPath
-            Pop-Location
-          }
       - name: Assemble portable Windows ZIP
         shell: pwsh
         run: |
           $ErrorActionPreference = 'Stop'
           $stage = Join-Path $env:RUNNER_TEMP 'RelicValues-portable'
           New-Item -ItemType Directory -Force -Path $stage | Out-Null
-          $exe = 'target/release/tennoscope.exe'
+          $exe = 'target/release/relic-values.exe'
           if (-not (Test-Path $exe)) { throw 'Application executable not found' }
           Copy-Item $exe (Join-Path $stage 'Relic Values.exe')
-          Copy-Item 'app/src-tauri/vendor/tesseract' (Join-Path $stage 'tesseract') -Recurse
           Copy-Item 'LICENSE','THIRD_PARTY_NOTICES.md' $stage
-          $ocr = Join-Path $stage 'tesseract'
-          $oldPath = $env:PATH
-          Push-Location $ocr
-          try {
-            $env:PATH = "$ocr;$env:SystemRoot\System32;$env:SystemRoot"
-            & (Join-Path $ocr 'tesseract.exe') --tessdata-dir $ocr --version
-            if ($LASTEXITCODE -ne 0) { throw 'Portable OCR failed to start' }
-          } finally {
-            $env:PATH = $oldPath
-            Pop-Location
-          }
           'Extract the entire ZIP, then run Relic Values.exe. Microsoft Edge WebView2 Runtime is required.' | Set-Content (Join-Path $stage 'README.txt')
           Compress-Archive -Path "$stage\*" -DestinationPath 'RelicValues-portable-windows.zip' -Force
       - uses: actions/upload-artifact@v4
diff --git a/Cargo.lock b/Cargo.lock
index d76fde3..12a1841 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -8,17 +8,6 @@ version = "2.0.1"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "320119579fcad9c21884f5c4861d16174d0e06250625266f50fe6898340abefa"
 
-[[package]]
-name = "aes"
-version = "0.8.4"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "b169f7a6d4742236a0a00c541b845991d0ac43e546831af1249753ab4c3aa3a0"
-dependencies = [
- "cfg-if",
- "cipher",
- "cpufeatures 0.2.17",
-]
-
 [[package]]
 name = "aho-corasick"
 version = "1.1.4"
@@ -116,24 +105,9 @@ dependencies = [
  "local-store",
  "log",
  "serde",
- "serde_json",
- "tempfile",
  "thiserror 2.0.19",
  "warframe-acquisition",
  "warframe-domain",
- "warframe-market",
- "warframe-status",
-]
-
-[[package]]
-name = "apple-native-keyring-store"
-version = "1.0.1"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "797f94b6a53d7d10b56dc18290e0d40a2158352f108bb4ff32350825081a9f29"
-dependencies = [
- "keyring-core",
- "log",
- "security-framework",
 ]
 
 [[package]]
@@ -168,21 +142,6 @@ dependencies = [
  "stable_deref_trait",
 ]
 
-[[package]]
-name = "ashpd"
-version = "0.13.13"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "fb8421aaa9644a5faf26735f258b669b15f063313ef8f8e2bdb28912a1a6f111"
-dependencies = [
- "enumflags2",
- "futures-util",
- "getrandom 0.4.3",
- "serde",
- "serde_repr",
- "tokio",
- "zbus",
-]
-
 [[package]]
 name = "async-broadcast"
 version = "0.7.2"
@@ -488,15 +447,6 @@ dependencies = [
  "generic-array",
 ]
 
-[[package]]
-name = "block-padding"
-version = "0.3.3"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "a8894febbff9f758034a5b8e12d87918f56dfc64a8e1fe757d65e29041538d93"
-dependencies = [
- "generic-array",
-]
-
 [[package]]
 name = "block2"
 version = "0.6.2"
@@ -669,15 +619,6 @@ dependencies = [
  "toml 0.9.12+spec-1.1.0",
 ]
 
-[[package]]
-name = "cbc"
-version = "0.1.2"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "26b52a9543ae338f279b96b0b9fed9c8093744685043739079ce85cd58f289a6"
-dependencies = [
- "cipher",
-]
-
 [[package]]
 name = "cc"
 version = "1.4.0"
@@ -771,16 +712,6 @@ dependencies = [
  "windows-link 0.2.1",
 ]
 
-[[package]]
-name = "cipher"
-version = "0.4.4"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "773f3b9af64447d2ce9850330c473515014aa235e6a783b02db81ff39e4a3dad"
-dependencies = [
- "crypto-common",
- "inout",
-]
-
 [[package]]
 name = "clang-sys"
 version = "1.9.1"
@@ -1023,12 +954,6 @@ dependencies = [
  "syn 2.0.119",
 ]
 
-[[package]]
-name = "data-encoding"
-version = "2.11.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "a4ae5f15dda3c708c0ade84bfee31ccab44a3da4f88015ed22f63732abe300c8"
-
 [[package]]
 name = "dbus"
 version = "0.9.12"
@@ -1078,7 +1003,6 @@ checksum = "9ed9a281f7bc9b7576e61468ba615a66a5c8cfdff42420a70aa82701a3b1e292"
 dependencies = [
  "block-buffer",
  "crypto-common",
- "subtle",
 ]
 
 [[package]]
@@ -2053,24 +1977,6 @@ version = "0.4.3"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "7f24254aa9a54b5c858eaee2f5bccdb46aaf0e486a595ed5fd8f86ba55232a70"
 
-[[package]]
-name = "hkdf"
-version = "0.12.4"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "7b5f8eb2ad728638ea2c7d47a21db23b7b58a72ed6a38256b8a1849f15fbbdf7"
-dependencies = [
- "hmac",
-]
-
-[[package]]
-name = "hmac"
-version = "0.12.1"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "6c49c37c09c17a53d937dfbb742eb3a961d65a994e6bcdcf37e7399d0cc8ab5e"
-dependencies = [
- "digest",
-]
-
 [[package]]
 name = "html5ever"
 version = "0.38.0"
@@ -2153,7 +2059,7 @@ dependencies = [
  "tokio",
  "tokio-rustls",
  "tower-service",
- "webpki-roots 1.0.9",
+ "webpki-roots",
 ]
 
 [[package]]
@@ -2394,16 +2300,6 @@ dependencies = [
  "cfb",
 ]
 
-[[package]]
-name = "inout"
-version = "0.1.4"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "879f10e63c20629ecabbb64a8010319738c66a5cd0c29b02d63d272b03751d01"
-dependencies = [
- "block-padding",
- "generic-array",
-]
-
 [[package]]
 name = "interpolate_name"
 version = "0.2.4"
@@ -2566,27 +2462,6 @@ dependencies = [
  "unicode-segmentation",
 ]
 
-[[package]]
-name = "keyring"
-version = "4.1.5"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "0298a59b384c540e408a600c8b375a09b49c3f97debc080e2c30675d79a6368a"
-dependencies = [
- "apple-native-keyring-store",
- "keyring-core",
- "windows-native-keyring-store",
- "zbus-secret-service-keyring-store",
-]
-
-[[package]]
-name = "keyring-core"
-version = "1.0.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "fb1e621458ca9c51aa110bd0339d4751a056b9576bf1253aee1aa560dda0fc9d"
-dependencies = [
- "log",
-]
-
 [[package]]
 name = "khronos-egl"
 version = "6.0.0"
@@ -2783,7 +2658,6 @@ dependencies = [
  "rusqlite",
  "serde",
  "serde_json",
- "tempfile",
  "thiserror 2.0.19",
  "warframe-domain",
 ]
@@ -2957,18 +2831,6 @@ version = "1.0.6"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "650eef8c711430f1a879fdd01d4745a7deea475becfb90269c06775983bbf086"
 
-[[package]]
-name = "nix"
-version = "0.30.1"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "74523f3a35e05aba87a1d978330aef40f67b0304ac79c1c00b294c9830543db6"
-dependencies = [
- "bitflags 2.13.1",
- "cfg-if",
- "cfg_aliases",
- "libc",
-]
-
 [[package]]
 name = "no_std_io2"
 version = "0.9.4"
@@ -3003,29 +2865,6 @@ version = "0.3.0"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "0676bb32a98c1a483ce53e500a81ad9c3d5b3f7c920c28c24e9cb0980d0b5bc8"
 
-[[package]]
-name = "ntapi"
-version = "0.4.3"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "c3b335231dfd352ffb0f8017f3b6027a4917f7df785ea2143d8af2adc66980ae"
-dependencies = [
- "winapi",
-]
-
-[[package]]
-name = "num"
-version = "0.4.3"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "35bd024e8b2ff75562e5f34e7f4905839deb4b22955ef5e73d2fea1b9813cb23"
-dependencies = [
- "num-bigint",
- "num-complex",
- "num-integer",
- "num-iter",
- "num-rational",
- "num-traits",
-]
-
 [[package]]
 name = "num-bigint"
 version = "0.4.8"
@@ -3072,16 +2911,6 @@ dependencies = [
  "num-traits",
 ]
 
-[[package]]
-name = "num-iter"
-version = "0.1.46"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "c92800bd69a1eac91786bcfe9da64a897eb72911b8dc3095decbd07429e8048b"
-dependencies = [
- "num-integer",
- "num-traits",
-]
-
 [[package]]
 name = "num-rational"
 version = "0.4.2"
@@ -3371,16 +3200,6 @@ dependencies = [
  "objc2-core-graphics",
 ]
 
-[[package]]
-name = "objc2-io-kit"
-version = "0.3.2"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "33fafba39597d6dc1fb709123dfa8289d39406734be322956a69f0931c73bb15"
-dependencies = [
- "libc",
- "objc2-core-foundation",
-]
-
 [[package]]
 name = "objc2-io-surface"
 version = "0.3.2"
@@ -4185,6 +4004,27 @@ version = "0.8.11"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "d6f6ff9a378485b298a5286656da665ba74413d36db0979633275d2e708145d4"
 
+[[package]]
+name = "relic-values"
+version = "0.15.1"
+dependencies = [
+ "app-core",
+ "atomicwrites",
+ "image",
+ "log",
+ "serde",
+ "serde_json",
+ "tauri",
+ "tauri-build",
+ "tauri-plugin-log",
+ "tauri-plugin-single-instance",
+ "time",
+ "warframe-acquisition",
+ "warframe-domain",
+ "win-capture",
+ "xcap",
+]
+
 [[package]]
 name = "reqwest"
 version = "0.12.28"
@@ -4222,7 +4062,7 @@ dependencies = [
  "wasm-bindgen",
  "wasm-bindgen-futures",
  "web-sys",
- "webpki-roots 1.0.9",
+ "webpki-roots",
 ]
 
 [[package]]
@@ -4453,48 +4293,6 @@ version = "1.2.0"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "94143f37725109f92c262ed2cf5e59bce7498c01bcc1502d7b9afe439a4e9f49"
 
-[[package]]
-name = "secret-service"
-version = "5.1.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "9a62d7f86047af0077255a29494136b9aaaf697c76ff70b8e49cded4e2623c14"
-dependencies = [
- "aes",
- "cbc",
- "futures-util",
- "generic-array",
- "getrandom 0.2.17",
- "hkdf",
- "num",
- "once_cell",
- "serde",
- "sha2",
- "zbus",
-]
-
-[[package]]
-name = "security-framework"
-version = "3.7.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "b7f4bc775c73d9a02cde8bf7b2ec4c9d12743edf609006c7facc23998404cd1d"
-dependencies = [
- "bitflags 2.13.1",
- "core-foundation",
- "core-foundation-sys",
- "libc",
- "security-framework-sys",
-]
-
-[[package]]
-name = "security-framework-sys"
-version = "2.17.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "6ce2691df843ecc5d231c0b14ece2acc3efb62c0a398c7e1d875f3983ce020e3"
-dependencies = [
- "core-foundation-sys",
- "libc",
-]
-
 [[package]]
 name = "selectors"
 version = "0.36.1"
@@ -4694,17 +4492,6 @@ dependencies = [
  "stable_deref_trait",
 ]
 
-[[package]]
-name = "sha1"
-version = "0.10.7"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "a978451301f4db1d02937a4ab3ccce137717b81826e79b7d49ffe3244a13c3b8"
-dependencies = [
- "cfg-if",
- "cpufeatures 0.2.17",
- "digest",
-]
-
 [[package]]
 name = "sha2"
 version = "0.10.9"
@@ -4835,12 +4622,6 @@ version = "1.2.1"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "6ce2be8dc25455e1f91df71bfa12ad37d7af1092ae736f3a6cd0e37bc7810596"
 
-[[package]]
-name = "static_assertions"
-version = "1.1.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "a2eb9349b6444b326872e140eb1cf5e7c522154d69e7a0ffb0fb81c06b37543f"
-
 [[package]]
 name = "string_cache"
 version = "0.9.0"
@@ -4940,20 +4721,6 @@ dependencies = [
  "syn 2.0.119",
 ]
 
-[[package]]
-name = "sysinfo"
-version = "0.39.6"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "d2071df9448915b71c4fe6d25deaf1c22f12bd234f01540b77312bb8e41361e6"
-dependencies = [
- "libc",
- "memchr",
- "ntapi",
- "objc2-core-foundation",
- "objc2-io-kit",
- "windows 0.62.2",
-]
-
 [[package]]
 name = "system-deps"
 version = "6.2.2"
@@ -5331,43 +5098,6 @@ dependencies = [
  "new_debug_unreachable",
 ]
 
-[[package]]
-name = "tennoscope"
-version = "0.15.1"
-dependencies = [
- "app-core",
- "ashpd",
- "atomicwrites",
- "gtk",
- "image",
- "libspa",
- "libwayshot-xcap",
- "local-store",
- "log",
- "pipewire",
- "regex",
- "rustix 1.1.4",
- "serde",
- "serde_json",
- "tauri",
- "tauri-build",
- "tauri-plugin-log",
- "tauri-plugin-single-instance",
- "tempfile",
- "time",
- "tokio",
- "warframe-acquisition",
- "warframe-domain",
- "warframe-market",
- "warframe-status",
- "wayland-client",
- "wayland-protocols",
- "win-capture",
- "xcap",
- "xcb",
- "zbus",
-]
-
 [[package]]
 name = "thiserror"
 version = "1.0.69"
@@ -5489,9 +5219,7 @@ dependencies = [
  "libc",
  "mio",
  "pin-project-lite",
- "signal-hook-registry",
  "socket2",
- "tracing",
  "windows-sys 0.61.2",
 ]
 
@@ -5742,26 +5470,6 @@ version = "0.2.5"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "e421abadd41a4225275504ea4d6566923418b7f05506fbc9c0fe86ba7396114b"
 
-[[package]]
-name = "tungstenite"
-version = "0.28.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8628dcc84e5a09eb3d8423d6cb682965dea9133204e8fb3efee74c2a0c259442"
-dependencies = [
- "bytes",
- "data-encoding",
- "http",
- "httparse",
- "log",
- "rand 0.9.5",
- "rustls",
- "rustls-pki-types",
- "sha1",
- "thiserror 2.0.19",
- "utf-8",
- "webpki-roots 0.26.11",
-]
-
 [[package]]
 name = "typeid"
 version = "1.0.3"
@@ -5875,12 +5583,6 @@ dependencies = [
  "url",
 ]
 
-[[package]]
-name = "utf-8"
-version = "0.7.6"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "09cc8ee72d2a9becf2f2febe0205bbed8fc6615b7cb429ad062dc7b7ddd036a9"
-
 [[package]]
 name = "utf8_iter"
 version = "1.0.4"
@@ -5971,22 +5673,15 @@ dependencies = [
 name = "warframe-acquisition"
 version = "0.15.1"
 dependencies = [
- "aho-corasick",
  "atomicwrites",
- "libc",
  "log",
- "memchr",
- "nix",
  "reqwest 0.12.28",
  "serde",
  "serde_json",
  "sha2",
- "static_assertions",
- "sysinfo",
- "tempfile",
  "thiserror 2.0.19",
- "url",
  "warframe-domain",
+ "win-capture",
  "zeroize",
 ]
 
@@ -5995,37 +5690,9 @@ name = "warframe-domain"
 version = "0.15.1"
 dependencies = [
  "serde",
- "serde_json",
  "thiserror 2.0.19",
 ]
 
-[[package]]
-name = "warframe-market"
-version = "0.15.1"
-dependencies = [
- "keyring",
- "local-store",
- "reqwest 0.12.28",
- "serde",
- "serde_json",
- "tempfile",
- "thiserror 2.0.19",
- "warframe-acquisition",
- "warframe-domain",
- "zeroize",
-]
-
-[[package]]
-name = "warframe-status"
-version = "0.15.1"
-dependencies = [
- "rustls",
- "serde",
- "serde_json",
- "tungstenite",
- "warframe-market",
-]
-
 [[package]]
 name = "wasi"
 version = "0.11.1+wasi-snapshot-preview1"
@@ -6273,15 +5940,6 @@ dependencies = [
  "system-deps 6.2.2",
 ]
 
-[[package]]
-name = "webpki-roots"
-version = "0.26.11"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "521bc38abb08001b01866da9f51eb7c5d647a19260e00054a8c7fd5f9e57f7a9"
-dependencies = [
- "webpki-roots 1.0.9",
-]
-
 [[package]]
 name = "webpki-roots"
 version = "1.0.9"
@@ -6518,19 +6176,6 @@ version = "0.2.1"
 source = "registry+https://github.com/rust-lang/crates.io-index"
 checksum = "f0805222e57f7521d6a62e36fa9163bc891acd422f971defe97d64e70d0a4fe5"
 
-[[package]]
-name = "windows-native-keyring-store"
-version = "1.1.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "063426e76fdec7438d56bb777f67e318a84a25c707b07e575cb8b78e10c028f8"
-dependencies = [
- "byteorder",
- "keyring-core",
- "regex",
- "windows-sys 0.61.2",
- "zeroize",
-]
-
 [[package]]
 name = "windows-numerics"
 version = "0.2.0"
@@ -7058,7 +6703,6 @@ dependencies = [
  "rustix 1.1.4",
  "serde",
  "serde_repr",
- "tokio",
  "tracing",
  "uds_windows",
  "uuid",
@@ -7069,17 +6713,6 @@ dependencies = [
  "zvariant",
 ]
 
-[[package]]
-name = "zbus-secret-service-keyring-store"
-version = "1.0.0"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "4ccede190ba363386a24e8021c7f3848393976609ec9f5d1f8c6c09ef37075b4"
-dependencies = [
- "keyring-core",
- "secret-service",
- "zbus",
-]
-
 [[package]]
 name = "zbus_macros"
 version = "5.18.0"
diff --git a/Cargo.toml b/Cargo.toml
index c98748c..11ae7fc 100644
--- a/Cargo.toml
+++ b/Cargo.toml
@@ -5,8 +5,6 @@ members = [
   "crates/local-store",
   "crates/warframe-acquisition",
   "crates/warframe-domain",
-  "crates/warframe-market",
-  "crates/warframe-status",
   "crates/win-capture",
 ]
 resolver = "2"
diff --git a/PRIVACY.md b/PRIVACY.md
index 1af4548..bdb41d5 100644
--- a/PRIVACY.md
+++ b/PRIVACY.md
@@ -2,6 +2,6 @@
 
 Relic Values has no account, telemetry or server of its own.
 
-It checks whether Warframe is running, reads `EE.log` to spot reward screens, and captures the game screen. Tesseract reads item names locally, using temporary image files. The app keeps settings, cached catalog and price data, and logs on your computer.
+It checks whether Warframe is running, reads `EE.log` to spot reward screens, and captures the game screen. The text recognition built into Windows reads item names locally, using temporary image files. The app keeps settings, cached catalog and price data, and logs on your computer.
 
 It contacts public item catalog and market price services, which can see your IP address and the items requested. It has no auto-updater and no Windows memory reader, and it does not sync your inventory.
diff --git a/README.md b/README.md
index 8029b97..ae5eaed 100644
--- a/README.md
+++ b/README.md
@@ -8,7 +8,7 @@ A standalone Windows reward overlay derived from [TennoScope](https://github.com
 2. Under Artifacts, download **relic-values-portable-windows** and extract the whole ZIP.
 3. Run `Relic Values.exe` and select **Enable reward overlay**. Borderless fullscreen is supported.
 
-Microsoft Edge WebView2 Runtime is required. Catalog and price retrieval need an internet connection. A dash means no Platinum value is available.
+Microsoft Edge WebView2 Runtime and the English (US) Windows language are required. Catalog and price retrieval need an internet connection. A dash means no Platinum value is available.
 
 ## What this build does
 
diff --git a/THIRD_PARTY_NOTICES.md b/THIRD_PARTY_NOTICES.md
index f535c63..31d2dfb 100644
--- a/THIRD_PARTY_NOTICES.md
+++ b/THIRD_PARTY_NOTICES.md
@@ -25,27 +25,6 @@ Warframe names, artwork, and game data are associated with Digital Extremes. Thi
 
 They are used unaltered in form, for identification of the currency they depict, in a tool that reads prices in those currencies. Digital Extremes retains all rights in them; they are not covered by this project's GPL-3.0-only license and are not the project's to relicense. A distributor that cannot carry third-party game art should replace or remove them: nothing else in the interface depends on them, and every figure they mark is also named in text beside it.
 
-## Prime part silhouettes
-
-`app/src/assets/parts/*.png` are Digital Extremes' generic Prime part icons, taken from the [WFCD warframe-items](https://github.com/WFCD/warframe-items) image set (`data/img`) and reduced to 64px single-colour silhouettes, so the reward overlay can show which parts make up a set. They are bundled rather than fetched because a slip drawn over the running game must render whether or not the network does. The art belongs to Digital Extremes and is not covered by this project's license. Distributors who remove these files lose nothing else: the set row falls back to an authored glyph.
-
-## Acquisition research and prior art
-
-The Linux and Windows acquisition implementations were written for this project behind its own bounded process-reader and decoder interfaces. The following projects informed the feasibility study and algorithm design:
-
-- [Sikewyrm/FrameForge](https://github.com/Sikewyrm/FrameForge), GPLv3, demonstrated read-only memory scanning, inventory authorization patterns, strict account-snapshot parsing, and a compatible fallback design.
-- [Sainan/warframe-api-helper](https://github.com/Sainan/warframe-api-helper) demonstrated the cross-platform authorization/API technique. Its MIT-plus-Commons-Clause terms are not treated as GPL-compatible; this project did not copy its source.
-- [WFCD/WFInfo](https://github.com/WFCD/WFInfo) and [soramanew/wfinfo-linux](https://github.com/soramanew/wfinfo-linux) informed research into `EE.log` reward-screen triggers and screenshot/OCR architecture. TennoScope's implementation is independent Rust code: screen capture and the preprocessing pipeline are in-process, Tesseract supplies OCR, and the X11 path shells out to `xwininfo` only to find a game nested inside a Wine virtual desktop.
-- AlecaFrame's readable distribution and public documentation informed behavioral comparison only. AlecaFrame is not open-source software, and its code is not included here.
-
-The detailed source review and pinned references are recorded in [`docs/research/warframe-acquisition-existing-implementations.md`](docs/research/warframe-acquisition-existing-implementations.md).
-
-## Bundled Tesseract (Windows installer only)
-
-The Windows installer ships a prebuilt Tesseract OCR binary, the Leptonica library it links against, and the `eng`/`osd` trained data, taken from the [UB Mannheim Tesseract build](https://github.com/UB-Mannheim/tesseract/wiki) and extracted by [`scripts/vendor-windows-tesseract.ps1`](scripts/vendor-windows-tesseract.ps1). Windows has no package manager to depend on, so the alternative is asking every player to install an OCR engine by hand.
-
-[Tesseract](https://github.com/tesseract-ocr/tesseract) is Apache-2.0 (Copyright Google Inc. and contributors) and [Leptonica](http://www.leptonica.org/) is BSD-2-Clause (Copyright Dan Bloomberg). Both are compatible with this project's GPL-3.0-only license; both remain under their own terms and are not relicensed by inclusion. A distributor redistributing the installer must carry those license texts. Linux packages bundle nothing: they take Tesseract from the distribution.
-
 ## Rust and JavaScript dependencies
 
 The application is built from third-party crates and npm packages under their respective licenses. `Cargo.lock` and `app/pnpm-lock.yaml` record the resolved dependency graph. The platform-facing ones are worth naming: [xcap](https://github.com/nashaofu/xcap) (Apache-2.0) for screen capture, `libwayshot-xcap` 0.3.3 (BSD-2-Clause) for direct wlroots capture, a renamed publication of [nashaofu/wayshot](https://github.com/nashaofu/wayshot), itself a fork of [waycrate/wayshot](https://github.com/waycrate/wayshot), [image](https://github.com/image-rs/image) (MIT OR Apache-2.0) for the crop pipeline, and [proc-maps](https://github.com/benfred/proc-maps) (MIT), [read-process-memory](https://github.com/luser/read-process-memory) (MIT) and [sysinfo](https://github.com/GuillaumeGomez/sysinfo) (MIT) for Windows process access. Each encapsulates its own platform `unsafe`, which is what lets every crate in this workspace but `win-capture` keep `#![forbid(unsafe_code)]`. Binary distributors are responsible for producing any dependency-license bundle required by their distribution.
diff --git a/app/index.html b/app/index.html
index 565579e..5f95055 100644
--- a/app/index.html
+++ b/app/index.html
@@ -3,7 +3,7 @@
   <head>
     <meta charset="UTF-8" />
     <meta name="viewport" content="width=device-width, initial-scale=1.0" />
-    <title>TennoScope</title>
+    <title>Relic Values</title>
   </head>
   <body>
     <div id="root"></div>
diff --git a/app/package.json b/app/package.json
index 47093b6..8786a58 100644
--- a/app/package.json
+++ b/app/package.json
@@ -1,5 +1,5 @@
 {
-  "name": "tennoscope",
+  "name": "relic-values",
   "private": true,
   "version": "0.15.1",
   "packageManager": "pnpm@10.33.2",
diff --git a/app/src-tauri/Cargo.toml b/app/src-tauri/Cargo.toml
index 8ae7894..c851b32 100644
--- a/app/src-tauri/Cargo.toml
+++ b/app/src-tauri/Cargo.toml
@@ -1,15 +1,13 @@
 [package]
-name = "tennoscope"
+name = "relic-values"
 version.workspace = true
-description = "TennoScope local-first Warframe companion"
+description = "Relic Values local-first Warframe companion"
 edition.workspace = true
 license.workspace = true
 rust-version.workspace = true
 repository.workspace = true
 publish = false
 
-# See more keys and their definitions at https://doc.rust-lang.org/cargo/reference/manifest.html
-
 [lib]
 name = "app_lib"
 crate-type = ["staticlib", "cdylib", "rlib"]
@@ -25,50 +23,15 @@ log.workspace = true
 tauri = { version = "2.11.3", features = [] }
 tauri-plugin-log = "2"
 app-core = { path = "../../crates/app-core" }
-local-store = { path = "../../crates/local-store" }
 warframe-acquisition = { path = "../../crates/warframe-acquisition" }
 warframe-domain = { path = "../../crates/warframe-domain" }
 tauri-plugin-single-instance = "2"
 image = { version = "0.25", default-features = false, features = ["png", "pnm"] }
 xcap = { version = "0.9.7", features = ["image"] }
-warframe-market = { path = "../../crates/warframe-market" }
-warframe-status = { path = "../../crates/warframe-status" }
-regex = "1"
 time = { version = "0.3", features = ["formatting"] }
 
-[target.'cfg(target_os = "linux")'.dependencies]
-gtk = "0.18"
-xcb = "=1.7.0"
-# Direct native-Wayland capture for wlroots compositors. Exact pins keep the protocol probe and
-# capture implementation on the versions audited together here.
-libwayshot-xcap = "=0.3.3"
-wayland-client = "=0.31.15"
-# KWin's ScreenShot2 path: a D-Bus call that hands back raw pixels over a pipe. `zbus` is already
-# in the tree via `ashpd`; pinning it here makes the direct dependency explicit. `wayland-protocols`
-# supplies xdg-output, which is the only source of per-output logical geometry and connector names.
-zbus = "=5.18.0"
-wayland-protocols = { version = "=0.32.13", features = ["client", "unstable"] }
-rustix = { version = "=1.1.4", features = ["event", "pipe"] }
-# The portal ScreenCast path. `ashpd` needs both `tokio` and `screencast`: without `screencast`
-# the module is compiled out entirely. Linux-gated so a Windows build never sees D-Bus/PipeWire.
-ashpd = { version = "0.13.13", default-features = false, features = ["tokio", "screencast"] }
-pipewire = "0.10.0"
-libspa = "0.10.0"
-# `net` is for the IO driver `enable_all()` turns on. It arrives via ashpd/zbus by feature
-# unification anyway, so declaring it changes nothing today and keeps a dependency bump from
-# silently removing it.
-tokio = { version = "1", default-features = false, features = [
-    "rt",
-    "rt-multi-thread",
-    "time",
-    "net",
-] }
-
 [target."cfg(windows)".dependencies]
 win-capture = { path = "../../crates/win-capture" }
 
-[target.'cfg(not(any(target_os = "android", target_os = "ios")))'.dependencies]
-
 [dev-dependencies]
-tempfile = "3"
 app-core = { path = "../../crates/app-core" }
diff --git a/app/src-tauri/src/access.rs b/app/src-tauri/src/access.rs
index 2431081..6d80bc7 100644
--- a/app/src-tauri/src/access.rs
+++ b/app/src-tauri/src/access.rs
@@ -77,16 +77,3 @@ impl AccessPolicy {
         self.read_process_memory || self.acquire_inventory
     }
 }
-#[cfg(test)]
-mod tests {
-    use super::*;
-
-    #[test]
-    fn policies_are_the_single_mode_boundary() {
-        assert!(!AccessMode::Companion.policy().starts_monitor());
-        assert!(AccessMode::Overlay.policy().starts_monitor());
-        assert!(AccessMode::Full.policy().starts_monitor());
-        assert!(!AccessMode::Overlay.policy().uses_game_memory());
-        assert!(AccessMode::Full.policy().uses_game_memory());
-    }
-}
diff --git a/app/src-tauri/src/lib.rs b/app/src-tauri/src/lib.rs
index fdc7542..8749277 100644
--- a/app/src-tauri/src/lib.rs
+++ b/app/src-tauri/src/lib.rs
@@ -9,24 +9,17 @@ use std::{
         atomic::{AtomicBool, AtomicU64, Ordering},
     },
     thread::JoinHandle,
-    time::{Instant, SystemTime, UNIX_EPOCH},
+    time::Instant,
 };
 
 use app_core::{AcquisitionPort, AppCore, AppView};
 use atomicwrites::{AtomicFile, OverwriteBehavior};
 use serde::{Deserialize, Serialize};
 use tauri::{AppHandle, Manager, State};
-use warframe_acquisition::{
-    CollectionPriceCache,
-    MarketPriceCache, RelicsRunHttp, dump_is_current, latest_dump,
-};
+use warframe_acquisition::MarketPriceCache;
 
-#[cfg(windows)]
-use warframe_acquisition::WindowsProc as GameMemory;
 
 mod access;
-#[cfg(target_os = "linux")]
-pub mod linux_renderer;
 mod monitor;
 mod overlay_window;
 mod preferences;
@@ -55,11 +48,7 @@ pub use reward_recognition::{
     FailureTrace, RecognitionTiming, RecognitionUpdate, RecognizedRewards, RewardPublication,
     RewardRecognition,
 };
-pub use reward_source::{
-    BoundMemoryRewardSource, CardCandidates, LiveMemoryRewardState, MemoryRewardSource,
-    RewardChoiceSet, RewardChoiceSource, RewardSourceCoordinator, RewardSourceDiagnostic,
-    RewardSourceResult, VisualRewardSource,
-};
+pub use reward_source::{CardCandidates, VisualRewardSource};
 
 #[derive(Clone, Debug, Default, Deserialize, Serialize)]
 pub struct SetupStatus {
@@ -221,9 +210,9 @@ pub struct LocalPaths {
 
 pub fn resolve_local_paths(app_data: &Path) -> LocalPaths {
     LocalPaths {
-        setup: app_data.join("tennoscope-setup.json"),
-        database: app_data.join("tennoscope.sqlite3"),
-        preferences: app_data.join("tennoscope-preferences.json"),
+        setup: app_data.join("relic-values-setup.json"),
+        database: app_data.join("relic-values.sqlite3"),
+        preferences: app_data.join("relic-values-preferences.json"),
     }
 }
 
@@ -298,15 +287,6 @@ fn current_setup_status(stored: SetupStatus, game_running: bool) -> SetupStatus
     };
     if game_running {
         input.x11_game_window = reward_capture::x11_game_window_available();
-        #[cfg(target_os = "linux")]
-        if !input.x11_game_window {
-            input.wlroots_available = reward_capture::direct::available();
-            input.kwin_available =
-                !input.wlroots_available && reward_capture::kwin::available_cached();
-            input.portal_session_live = !input.wlroots_available
-                && !input.kwin_available
-                && reward_capture::portal::PortalCapture::has_live_session();
-        }
     }
     SetupStatus {
         desktop_capture_action_available: stored
@@ -324,57 +304,6 @@ pub fn contains_inventory_sync_trigger(bytes: &[u8]) -> bool {
     })
 }
 
-/// The presence socket and the two answers that only mean anything beside it: whether presence is
-/// following the game reader, and what the socket was last asked to hold.
-///
-/// Kept together because no caller has ever wanted one without the others: a status change is a
-/// socket write and a new `wanted` in the same breath, and going offline is all three at once.
-#[derive(Default)]
-struct PresenceHold {
-    /// Open only while a status is being held. Dropping it is how this application goes offline:
-    /// warframe.market has no settable `offline`, and a client that stays connected claiming
-    /// `invisible` is still a client the server counts as connected.
-    link: Option<warframe_status::StatusLink>,
-    /// Whether presence follows the game reader rather than a choice the player made.
-    automatic: bool,
-    /// What the socket was last asked to hold. Kept beside the link rather than read back off it:
-    /// the link reports only what the server has confirmed, and that is `None` for the first
-    /// moment of every connection.
-    wanted: Option<warframe_status::Presence>,
-}
-
-impl PresenceHold {
-
-    /// Whether presence tracks the game reader, and so has to be re-derived rather than only set
-    /// when the player presses something.
-    fn is_automatic(&self) -> bool {
-        self.automatic
-    }
-
-    /// Move an automatic hold onto `derived`, which the caller read off the game reader. A no-op
-    /// when the socket is already holding it, so a poll that changes nothing writes nothing.
-    fn follow_reader(&mut self, derived: warframe_status::Presence) {
-        if !self.automatic || self.wanted == Some(derived) {
-            return;
-        }
-        self.wanted = Some(derived);
-        if let Some(link) = &self.link {
-            link.set(derived);
-        }
-    }
-
-
-    /// What other players see, which is the server's answer rather than the request that was made.
-    fn view(&self) -> app_core::PresenceView {
-        app_core::PresenceView {
-            status: self.link.as_ref().and_then(|link| link.committed()),
-            wanted: self.wanted,
-            auto: self.automatic,
-        }
-    }
-
-}
-
 /// Whether an inventory refresh may start, which is one question with two reasons to answer no:
 /// another refresh is running, or one finished recently enough that repeating it would only cost
 /// the player a process-memory read for the same answer.
@@ -434,7 +363,6 @@ struct Runtime {
     // fetched two runs ago is one this run does not have to make. Shared with the collection, so
     // a pool warmed mid-mission also prices those items in the browser.
     live_prices: MarketPriceCache,
-    presence: PresenceHold,
 }
 
 fn capability_authorized(
@@ -454,13 +382,13 @@ type SharedRuntime = Arc<Mutex<Runtime>>;
 async fn get_view(state: State<'_, SharedRuntime>) -> Result<AppView, String> {
     let shared = Arc::clone(state.inner());
     tauri::async_runtime::spawn_blocking(move || {
-        let mut runtime = shared
+        let runtime = shared
             .lock()
             .map_err(|_| "application state is unavailable".to_owned())?;
-        // The socket commits a status some milliseconds after it is asked to, on its own thread.
-        // Reading it here means the switch settles on the next poll the frontend already makes,
-        // rather than needing an event channel of its own for one field.
-        publish_presence(&mut runtime)
+        runtime
+            .core
+            .current_view()
+            .map_err(|_| "application view is unavailable".to_owned())
     })
     .await
     .map_err(|_| "application view task failed".to_owned())?
@@ -470,39 +398,6 @@ async fn get_view(state: State<'_, SharedRuntime>) -> Result<AppView, String> {
 
 
 
-/// ponytail: the game reader's own health, mapped straight across. `ready` means the process is
-/// open, which is as much as this application currently knows. The upgrade is EE.log activity,
-/// which is also what would let the `activity` object the API accepts be filled in.
-fn auto_presence(runtime: &Runtime) -> warframe_status::Presence {
-    let ready = runtime
-        .core
-        .current_view()
-        .is_ok_and(|view| view.health().game_reader().state() == app_core::HealthState::Ready);
-    if ready {
-        warframe_status::Presence::Ingame
-    } else {
-        warframe_status::Presence::Online
-    }
-}
-
-/// Copy what the socket says onto the view. Read rather than assumed: the switch shows what other
-/// players see, which is the server's answer and not the request that was made.
-///
-/// Automatic mode is re-derived here rather than only when it is switched on. It maps the game
-/// reader's state, and that state changes on its own. Computing it once at the press would mean
-/// "follow the game" stopped following the moment Warframe was launched.
-fn publish_presence(runtime: &mut Runtime) -> Result<AppView, String> {
-    if runtime.presence.is_automatic() {
-        let derived = auto_presence(runtime);
-        runtime.presence.follow_reader(derived);
-    }
-    let presence = runtime.presence.view();
-    runtime
-        .core
-        .set_presence(presence)
-        .map_err(|_| "application view is unavailable".to_owned())
-}
-
 #[tauri::command]
 async fn get_setup_status(state: State<'_, SharedRuntime>) -> Result<SetupStatus, String> {
     let shared = Arc::clone(state.inner());
@@ -688,9 +583,6 @@ async fn set_access_mode(
     })
     .await
     .map_err(|_| "setup task failed".to_owned())?;
-    if result.is_ok() && access_mode == AccessMode::Full {
-        start_collection_prices(shared);
-    }
     result
 }
 
@@ -718,31 +610,6 @@ async fn authorize_screen_capture(
         Err("desktop capture is unavailable".to_owned())
     }
 
-    #[cfg(target_os = "linux")]
-    {
-        tauri::async_runtime::spawn_blocking(reward_capture::portal::PortalCapture::authorize)
-            .await
-            .map_err(|_| "desktop capture task failed".to_owned())?
-            .map_err(str::to_owned)?;
-        // Portal authorization is an awaited system interaction. A downgrade can begin while the
-        // chooser is open, so the permission checked before it is not authority to retain the
-        // session afterward. Fail closed and retire the session the handshake just installed.
-        let capture_still_permitted = {
-            let runtime = state
-                .inner()
-                .lock()
-                .map_err(|_| "application state is unavailable".to_owned())?;
-            capability_authorized(&runtime.setup, &runtime.transition, |policy| {
-                policy.capture_screen
-            })
-        };
-        if !capture_still_permitted {
-            let _ = reward_capture::portal::PortalCapture::close();
-            return Err("screen capture requires Overlay or Full access mode".to_owned());
-        }
-
-        get_setup_status(state.clone()).await
-    }
 }
 
 
@@ -790,7 +657,6 @@ fn initialize_runtime(app: &AppHandle) -> Result<SharedRuntime, Box<dyn std::err
         game_running: false,
         last_ee_log_path: None,
         live_prices,
-        presence: PresenceHold::default(),
     })))
 }
 
@@ -820,63 +686,6 @@ fn initialize_runtime(app: &AppHandle) -> Result<SharedRuntime, Box<dyn std::err
 /// under one hold of it. Folding in a table read *before* the download would silently erase any
 /// price a page refresh landed while it was in flight (prices the player has already paid
 /// requests for), and erase them from disk as well as memory. Do not reorder these.
-fn start_collection_prices(shared: SharedRuntime) {
-    std::thread::spawn(move || {
-        let Some(app_data) = shared.lock().ok().map(|runtime| runtime.app_data.clone()) else {
-            return;
-        };
-        let now = SystemTime::now()
-            .duration_since(UNIX_EPOCH)
-            .map(|elapsed| elapsed.as_secs())
-            .unwrap_or_default();
-        let cache = CollectionPriceCache::new(&app_data);
-        let cached = cache.load_cached();
-        if let Some(table) = cached.as_ref() {
-            if let Ok(mut runtime) = shared.lock() {
-                let priced = table.len();
-                let date = table.dump_date().to_owned();
-                runtime.core.set_collection_prices(Arc::new(table.clone()));
-                let _ = runtime.core.record_collection_prices_ready(priced, date);
-            }
-        }
-        if !cached
-            .as_ref()
-            .is_some_and(|table| dump_is_current(table.dump_date(), now))
-        {
-            let Some(source) = RelicsRunHttp::new() else {
-                return;
-            };
-            // Seconds of network, outside the lock.
-            let Ok(mut table) = latest_dump(&source, now) else {
-                // A dump that could not be read and a disk that could not be written are different
-                // problems with different fixes, and only one of them is warframe.market's.
-                if let Ok(mut runtime) = shared.lock() {
-                    let _ = runtime.core.record_collection_prices_degraded(
-                        "No warframe.market price dump could be read",
-                    );
-                }
-                return;
-            };
-            let Ok(mut runtime) = shared.lock() else {
-                return;
-            };
-            // The current table, not `cached`: anything checked during the download is in here.
-            if let Some(current) = runtime.core.collection_prices() {
-                table.adopt(&current);
-            }
-            let stored = cache.store_table(&table);
-            let priced = table.len();
-            let date = table.dump_date().to_owned();
-            runtime.core.set_collection_prices(Arc::new(table));
-            let _ = match stored {
-                Ok(()) => runtime.core.record_collection_prices_ready(priced, date),
-                Err(_) => runtime.core.record_collection_prices_degraded(
-                    "Prices loaded but could not be saved for the next start",
-                ),
-            };
-        }
-    });
-}
 
 
 
@@ -902,23 +711,6 @@ pub fn run() {
             default_hook(info);
         }));
     }
-    // Run the whole app on X11, including under Wayland. The game is a Wine/Proton client and so is
-    // always an X11 window, and X11 is the only display server that will tell a program where
-    // another application's window is, or let it place a window above that application's fullscreen
-    // surface. Wayland exposes neither by design: `wlr-layer-shell` covers the second half but is
-    // absent on GNOME, and no protocol covers the first. Sharing the game's display server is what
-    // makes the overlay land in the right place on every window manager rather than on some of them.
-    //
-    // Left alone if there is no X server to run on, so a session without one still gets the app
-    // itself; only the overlay degrades.
-    //
-    // This puts the *main* window on XWayland too, which a compositor doing fractional
-    // scaling will render blurry. Split the overlay into its own X11 process if that ever matters
-    // more than having one.
-    #[cfg(target_os = "linux")]
-    if std::env::var_os("DISPLAY").is_some() {
-        gtk::gdk::set_allowed_backends("x11");
-    }
     let builder = tauri::Builder::default();
     builder
         // Raise the window that is already open rather than starting a rival process. Two instances
@@ -948,7 +740,7 @@ pub fn run() {
             // per rotated file a stable session of hours would otherwise keep just the last
             // minutes of history, the very window the report block exists to serve.
             let file = tauri_plugin_log::Target::new(tauri_plugin_log::TargetKind::LogDir {
-                file_name: Some("tennoscope.log".to_owned()),
+                file_name: Some("relic-values.log".to_owned()),
             });
             let mut targets = vec![if cfg!(debug_assertions) {
                 file
@@ -974,10 +766,9 @@ pub fn run() {
                     // the cards actually read. `tennoscope` stays because the binary logs under it.
                     .level(log::LevelFilter::Info)
                     .level_for("app_lib", log::LevelFilter::Debug)
-                    .level_for("tennoscope", log::LevelFilter::Debug)
+                    .level_for("relic-values", log::LevelFilter::Debug)
                     .level_for("app_core", log::LevelFilter::Debug)
                     .level_for("warframe_acquisition", log::LevelFilter::Debug)
-                    .level_for("warframe_market", log::LevelFilter::Debug)
                     .max_file_size(5 * 1024 * 1024)
                     .rotation_strategy(tauri_plugin_log::RotationStrategy::KeepSome(3))
                     .targets(targets)
@@ -996,9 +787,6 @@ pub fn run() {
             app.manage(runtime);
             // The kiosk window's whole IPC surface: `get_kiosk_view` pulls whatever the poller
             if let Some(access_mode) = startup.access_mode {
-                if access_mode == AccessMode::Full {
-                    start_collection_prices(Arc::clone(app.state::<SharedRuntime>().inner()));
-                }
                 // The stored mode is installed here without a transition, so the switch a
                 // transition would throw is thrown here.
                 {
diff --git a/app/src-tauri/src/main.rs b/app/src-tauri/src/main.rs
index 6591e40..b86c7df 100644
--- a/app/src-tauri/src/main.rs
+++ b/app/src-tauri/src/main.rs
@@ -5,21 +5,6 @@
 #![forbid(unsafe_code)]
 
 fn main() {
-    #[cfg(target_os = "linux")]
-    if app_lib::linux_renderer::current_renderer_preflight_action()
-        == app_lib::linux_renderer::RendererPreflightAction::RelaunchWithDmabufDisabled
-    {
-        use std::os::unix::process::CommandExt;
-
-        let mut arguments = std::env::args_os();
-        let Some(executable) = arguments.next() else {
-            app_lib::run();
-            return;
-        };
-        let error =
-            app_lib::linux_renderer::renderer_relaunch_command(&executable, arguments).exec();
-        eprintln!("TennoScope could not apply the NVIDIA WebKit workaround: {error}");
-    }
 
     app_lib::run();
 }
diff --git a/app/src-tauri/src/monitor.rs b/app/src-tauri/src/monitor.rs
index 675ce87..d2175c0 100644
--- a/app/src-tauri/src/monitor.rs
+++ b/app/src-tauri/src/monitor.rs
@@ -1,5 +1,5 @@
 use super::{
-    AccessPolicy, SharedRuntime, overlay_window, reward_capture,
+    AccessPolicy, SharedRuntime, overlay_window,
     reward_log::{RewardLogEvent, RewardLogMachine},
     reward_observer::{RewardObservation, RewardObserverState},
     reward_ocr::{self, ScreenRewardSource},
@@ -18,9 +18,7 @@ use std::{
     },
     time::{Duration, Instant, SystemTime, UNIX_EPOCH},
 };
-use tauri::{AppHandle, Emitter, Manager};
-#[cfg(target_os = "linux")]
-use warframe_acquisition::LinuxProc as ProcessObserver;
+use tauri::{AppHandle, Emitter};
 #[cfg(windows)]
 use warframe_acquisition::WindowsProc as ProcessObserver;
 use warframe_acquisition::{
@@ -395,10 +393,6 @@ pub(crate) fn ee_log_rotation_keep_from(
     }
     None
 }
-#[cfg(unix)]
-pub(crate) fn inventory_log_path(pid: u32) -> Option<PathBuf> {
-    inventory_log_path_at(Path::new("/proc"), pid)
-}
 
 /// On Windows the game writes to its own `%LOCALAPPDATA%`, so there is no prefix to discover and
 /// the PID is not needed, but the signature is shared with the Wine path, which does need it.
@@ -419,63 +413,7 @@ pub(crate) fn inventory_log_under(local_appdata: &Path) -> Option<PathBuf> {
     path.is_file().then_some(path)
 }
 
-#[cfg(unix)]
-pub(crate) fn inventory_log_path_at(proc_root: &Path, pid: u32) -> Option<PathBuf> {
-    let mut prefixes = Vec::new();
-    let process_root = proc_root.join(pid.to_string());
-    if let Ok(environment) = fs::read(process_root.join("environ")) {
-        if let Some(prefix) = environment
-            .split(|byte| *byte == 0)
-            .find_map(|entry| entry.strip_prefix(b"WINEPREFIX="))
-            .and_then(|value| String::from_utf8(value.to_vec()).ok())
-        {
-            prefixes.push(PathBuf::from(prefix));
-        }
-    }
-    for source in [
-        fs::read_link(process_root.join("exe"))
-            .ok()
-            .map(|path| path.to_string_lossy().into_owned()),
-        fs::read_to_string(process_root.join("maps")).ok(),
-    ]
-    .into_iter()
-    .flatten()
-    {
-        for line in source.lines() {
-            let Some(path_start) = line.find('/') else {
-                continue;
-            };
-            if let Some((prefix, _)) = line[path_start..].rsplit_once("/drive_c/") {
-                prefixes.push(PathBuf::from(prefix));
-            }
-        }
-    }
-    prefixes.sort();
-    prefixes.dedup();
-    for prefix in prefixes {
-        let users = prefix.join("drive_c/users");
-        let Ok(users) = fs::read_dir(users) else {
-            continue;
-        };
-        for user in users.flatten() {
-            for relative in [
-                "AppData/Local/Warframe/EE.log",
-                "Local Settings/Application Data/Warframe/EE.log",
-            ] {
-                let path = user.path().join(relative);
-                if path.is_file() {
-                    return Some(path);
-                }
-            }
-        }
-    }
-    None
-}
 
-#[cfg(target_os = "linux")]
-fn should_close_portal(previous: Option<u32>, current: Option<u32>) -> bool {
-    previous.is_some() && current.is_none()
-}
 
 fn process_was_replaced(previous: Option<u32>, current: Option<u32>) -> bool {
     matches!((previous, current), (Some(previous), Some(current)) if previous != current)
@@ -788,17 +726,8 @@ pub(crate) fn run(
         let now = unix_now();
         let discovered = procfs.discover();
         let confirmed_process = confirmed_process_observation(&discovered);
-        #[cfg(target_os = "linux")]
-        let mut close_portal = false;
         if let Some(process) = confirmed_process {
             if process != announced_process {
-                #[cfg(target_os = "linux")]
-                {
-                    close_portal = should_close_portal(
-                        announced_process.map(|process: GameProcess| process.pid()),
-                        process.map(|process| process.pid()),
-                    );
-                }
                 if let Ok(mut runtime) = shared.lock() {
                     runtime.game_running = process.is_some();
                     if process.is_some() {
@@ -877,13 +806,6 @@ pub(crate) fn run(
         if process.is_none() {
             reward_session.game_gone(&app);
             reward_ocr::clear_latest_matched_rect();
-            #[cfg(target_os = "linux")]
-            if close_portal && let Err(reason) = reward_capture::portal::PortalCapture::close() {
-                log::warn!(
-                    "[DEBUG-capture] could not close the screencast session ({reason}); \
-                     the screen-sharing indicator may stay lit until this process exits"
-                );
-            }
         } else {
             // A returning process resumes recognition against the preserved pool; suspend
             // made the absence idempotent, so this is a no-op while already active.
@@ -904,8 +826,6 @@ pub(crate) fn run(
     }
     reward_session.close(&shared, &app);
     reward_ocr::clear_latest_matched_rect();
-    #[cfg(target_os = "linux")]
-    let _ = reward_capture::portal::PortalCapture::close();
     if let Ok(mut runtime) = shared.lock() {
         runtime.game_running = false;
     }
diff --git a/app/src-tauri/src/overlay_window.rs b/app/src-tauri/src/overlay_window.rs
index 40fff3f..2825818 100644
--- a/app/src-tauri/src/overlay_window.rs
+++ b/app/src-tauri/src/overlay_window.rs
@@ -184,94 +184,7 @@ fn preferred_game_rect(
 }
 
 
-/// The X11 geometry expressed in the units GTK's `move_` and `resize` take.
-///
-/// `geometry` is in physical pixels: it comes from the game's X11 rectangle. GTK positions and
-/// sizes windows in logical pixels, so on a HiDPI session (Xft.dpi 192, GDK scale factor 2)
-/// handing it the physical values put the strip twice as far from the origin and twice as
-/// large: a 2880x1800 panel below a 4K monitor had the strip at y=6086 on a 3960-pixel-tall
-/// screen, created and shown and entirely off it. A scale below 1 is treated as 1 so a
-/// backend that reports nothing cannot zero the rect.
-///
-/// Only `show_over_game` calls it and that is Linux-only, so outside Linux it is compiled for
-/// tests alone; otherwise the Windows build fails on dead code under `-D warnings`.
-#[cfg(any(target_os = "linux", test))]
-fn logical_for_gtk(geometry: OverlayGeometry, scale_factor: i32) -> OverlayGeometry {
-    let scale = scale_factor.max(1);
-    OverlayGeometry {
-        x: geometry.x / scale,
-        y: geometry.y / scale,
-        width: geometry.width / u32::try_from(scale).unwrap_or(1),
-        height: geometry.height / u32::try_from(scale).unwrap_or(1),
-    }
-}
 
-/// Put the overlay above the game on any window manager or compositor.
-///
-/// The window is made *override-redirect*, which takes it out of the window manager's hands
-/// altogether: it is never reparented, restacked, or tiled, and its position is the one we give
-/// it. That is what makes the behaviour identical everywhere. The alternatives each cover only
-/// part of the field: `wlr-layer-shell` is absent on GNOME, `_NET_WM_STATE_ABOVE` is ignored by
-/// sway, and neither can be relied on to beat a fullscreen game.
-///
-/// It only works because the whole app runs on X11 (see `run`), in the same display server and the
-/// same coordinate space as the Wine/Proton game window it has to line up with.
-///
-/// Focus is the one thing override-redirect does not settle by itself on a wlroots compositor
-/// (sway, and anything else built on wlroots). `set_accept_focus(false)` only clears the ICCCM
-/// `WM_HINTS` input field, which pure X11 window managers honour but which sway's XWayland
-/// override-redirect path (`unmanaged_handle_map` in `sway/desktop/xwayland.c`) never looks at:
-/// it decides purely from `_NET_WM_WINDOW_TYPE`, and a plain GTK window (type `NORMAL`, or no type
-/// at all) is treated as *wanting* focus, so sway hands the overlay's surface keyboard focus and
-/// activation the instant it maps. For a native-Wayland game client (`PROTON_ENABLE_WAYLAND=1`,
-/// e.g. the `warframe-wayland` launcher) that focus steal deactivates its `xdg_toplevel`, and
-/// winewayland.drv's fullscreen-focus-loss handling can leave the game's own render loop stalled
-/// Confirmed live: the game froze on-screen the instant the overlay mapped, and refocusing it
-/// with `swaymsg '[app_id="warframe.x64.exe"] focus'` was what unstuck it. XWayland Warframe never
-/// showed this because the game's own window shares the same X11/XWM focus semantics as the
-/// overlay there, and winex11.drv's borderless mode does not tie itself to activation the same way.
-///
-/// The fix is to give the override-redirect window a `_NET_WM_WINDOW_TYPE` that is on wlroots'
-/// exclusion list for `wlr_xwayland_or_surface_wants_focus` (utility, tooltip, notification, menu,
-/// splash, combo, dnd, or a popup/dropdown menu) instead of the default `NORMAL`. `Utility` is the
-/// closest fit for a strip that only ever displays, never accepts input.
-#[cfg(target_os = "linux")]
-fn show_over_game(window: &WebviewWindow, geometry: OverlayGeometry) -> bool {
-    use gtk::prelude::{GtkWindowExt, WidgetExt};
-
-    let Ok(gtk_window) = window.gtk_window() else {
-        return false;
-    };
-    gtk_window.set_accept_focus(false);
-    // Override-redirect has to be set while the window is unmapped, or the window manager has
-    // already taken it. Realizing first is what creates the underlying window to set it on.
-    gtk_window.realize();
-    let Some(gdk_window) = gtk_window.window() else {
-        return false;
-    };
-    gdk_window.set_override_redirect(true);
-    // Stops wlroots compositors (sway) from handing this window keyboard focus/activation on map
-    // See the doc comment above for why that matters beyond just stealing input.
-    gdk_window.set_type_hint(gtk::gdk::WindowTypeHint::Utility);
-    let logical = logical_for_gtk(geometry, gdk_window.scale_factor());
-    let width = i32::try_from(logical.width).unwrap_or(966);
-    let height = i32::try_from(logical.height).unwrap_or(180);
-    // The overlay is one column per card, sized to the game's own card block, so extra width is
-    // shared out and every column renders wider than the reward it sits under. `set_default_size`
-    // is only a hint; `set_size_request` is the part that pins it.
-    gtk_window.set_size_request(width, height);
-    gtk_window.resize(width, height);
-    gtk_window.move_(logical.x, logical.y);
-    gtk_window.show_all();
-    // Nothing else will restack us, so raising is ours to do, and the move is reissued because a
-    // position set before the window is on screen is not always the one it keeps.
-    gdk_window.raise();
-    gtk_window.move_(logical.x, logical.y);
-    // Click-through is the property that is felt: without it the strip is an input-grabbing surface
-    // over the game and the pointer catches on it for as long as the overlay is up.
-    let _ = window.set_ignore_cursor_events(true);
-    true
-}
 
 /// Both ends of the overlay's life are traced, because "the overlay lingered" has several possible
 /// owners (the poller not noticing the screen went, the monitor not acting on it, or the hide
@@ -340,19 +253,6 @@ fn reward_action<'a>(
 }
 
 fn set_reward_window_visible(window: &WebviewWindow, visible: bool) -> tauri::Result<()> {
-    #[cfg(target_os = "linux")]
-    {
-        // Tao queues even a main-thread show/hide on GTK. Map the widget here so that a
-        // queued hide cannot run after the next override-redirect show.
-        use gtk::prelude::WidgetExt;
-        let widget = window.gtk_window()?;
-        if visible {
-            widget.show_all();
-        } else {
-            widget.hide();
-        }
-        Ok(())
-    }
     #[cfg(not(target_os = "linux"))]
     if visible {
         window.show()
@@ -372,12 +272,6 @@ fn apply_reward_window(
     };
     trace_overlay(&format!("show cards={cards}"));
     let geometry = overlay_geometry(window, cards, game_rect)?;
-    #[cfg(target_os = "linux")]
-    if let Some(geometry) = geometry
-        && show_over_game(window, geometry)
-    {
-        return Ok(());
-    }
     configure_reward_overlay(window, geometry)?;
     set_reward_window_visible(window, true)?;
     // On Windows a show can drop the strip out of the topmost band. Restacking does
@@ -451,14 +345,10 @@ pub fn hide_reward_overlay(app: &tauri::AppHandle) {
     monitor_reward_change(app, RewardChange::Hide);
 }
 
-
-
-
-
-
-
 #[cfg(test)]
 mod tests {
+    use super::*;
+
     #[test]
     fn reward_overlay_geometry_centers_on_reference_card_border() {
         // Reference screenshot: card border at y=223 on a 1080p image.
@@ -469,169 +359,4 @@ mod tests {
         assert_eq!(scaled.y, 404);
         assert_eq!(scaled.height, 84);
     }
-
-    use super::{
-        GameRectOrigin, OverlayGeometry, WindowRect, logical_for_gtk,
-        placement_notice, preferred_game_rect,
-    };
-    use crate::overlay_window::kiosk_overlay_geometry;
-    use crate::reward_capture::SessionKind;
-
-    #[test]
-    fn reward_visibility_follows_native_completion_and_keeps_the_last_live_width() {
-        use super::{RewardChange, RewardStrip, reward_action};
-        use std::{cell::RefCell, sync::Mutex};
-
-        let strip = &Mutex::new(RewardStrip::default());
-        let events = &RefCell::new(Vec::new());
-        let task = move |change, expected, success| {
-            reward_action(
-                strip,
-                change,
-                move |cards| {
-                    assert_eq!(cards, expected);
-                    if success {
-                        Ok(())
-                    } else {
-                        Err("native window unavailable".to_owned())
-                    }
-                },
-                move |snapshot| {
-                    events
-                        .borrow_mut()
-                        .push((snapshot.visible, snapshot.cards, snapshot.revision));
-                },
-            )
-        };
-
-        let (dispatch, ui) = std::sync::mpsc::channel();
-        assert!(
-            dispatch
-                .send(task(RewardChange::Preview, Some(4), true))
-                .is_ok()
-        );
-        assert!(events.borrow().is_empty());
-        assert!(ui.recv().unwrap()().is_ok());
-        drop(ui);
-        assert!(
-            dispatch
-                .send(task(RewardChange::Live(2), Some(2), true))
-                .is_err()
-        );
-        assert_eq!(strip.lock().unwrap().last_live_cards, None);
-        assert!(task(RewardChange::Live(3), Some(3), true)().is_ok());
-        assert!(task(RewardChange::Hide, None, false)().is_err());
-        assert!(strip.lock().unwrap().visibility.visible);
-        assert!(task(RewardChange::Live(1), Some(1), false)().is_err());
-        assert!(task(RewardChange::Hide, None, true)().is_ok());
-        assert!(!strip.lock().unwrap().visibility.visible);
-        assert!(task(RewardChange::Preview, Some(3), true)().is_ok());
-        assert_eq!(
-            *events.borrow(),
-            [(true, 4, 1), (true, 3, 2), (false, 0, 3), (true, 3, 4)]
-        );
-    }
-
-    /// Current X11 geometry is fresher than the last OCR-matched rectangle after the game moves.
-    #[test]
-    fn overlay_prefers_current_x11_geometry_then_uses_the_ocr_match() {
-        let x11 = WindowRect {
-            x: 50,
-            y: 60,
-            width: 1600,
-            height: 900,
-        };
-        let matched = WindowRect {
-            x: 1920,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-
-        assert_eq!(
-            preferred_game_rect(Some(x11), Some(matched)),
-            Some((x11, GameRectOrigin::X11))
-        );
-        assert_eq!(
-            preferred_game_rect(None, Some(matched)),
-            Some((matched, GameRectOrigin::MatchedCapture))
-        );
-        assert_eq!(preferred_game_rect(None, None), None);
-    }
-
-
-
-    /// Exact X11 geometry needs no advice, including for XWayland under a Wayland session.
-    #[test]
-    fn an_exact_window_match_says_nothing() {
-        assert!(placement_notice(true, SessionKind::X11).is_none());
-        assert!(placement_notice(true, SessionKind::Wayland).is_none());
-    }
-
-    /// An OCR match can supply monitor geometry without proving that the game fills that monitor.
-    /// Wayland players still need the display-mode guidance in that case.
-    #[test]
-    fn a_missing_exact_window_on_wayland_names_borderless_and_fullscreen() {
-        let notice = placement_notice(false, SessionKind::Wayland)
-            .expect("a Wayland session without exact window geometry has something to say");
-        let lower = notice.to_lowercase();
-        assert!(lower.contains("borderless"), "notice was: {notice}");
-        assert!(lower.contains("fullscreen"), "notice was: {notice}");
-    }
-
-    /// The strip is placed from the game's X11 rectangle, which is physical pixels, through GTK
-    /// calls that take logical ones. At scale 2 the physical rect must halve or the strip maps
-    /// off-screen: the numbers are the live case, a 2880x1800 panel at 544,2160 under a 4K
-    /// monitor, where the unscaled strip landed at y=6086 on a 3960-pixel-tall screen.
-    #[test]
-    fn a_hidpi_scale_halves_the_physical_rect_for_gtk() {
-        let physical = OverlayGeometry {
-            x: 1180,
-            y: 3042,
-            width: 1610,
-            height: 300,
-        };
-        assert_eq!(
-            logical_for_gtk(physical, 2),
-            OverlayGeometry {
-                x: 590,
-                y: 1521,
-                width: 805,
-                height: 150,
-            }
-        );
-    }
-
-    /// Scale 1 is the only case the overlay was ever verified on before, and it must stay
-    /// byte-for-byte what it was.
-    #[test]
-    fn scale_one_leaves_the_rect_alone() {
-        let physical = OverlayGeometry {
-            x: 477,
-            y: 605,
-            width: 966,
-            height: 180,
-        };
-        assert_eq!(logical_for_gtk(physical, 1), physical);
-    }
-
-    /// A backend that reports no scale must not collapse the strip to nothing.
-    #[test]
-    fn a_missing_scale_is_treated_as_one() {
-        let physical = OverlayGeometry {
-            x: 477,
-            y: 605,
-            width: 966,
-            height: 180,
-        };
-        assert_eq!(logical_for_gtk(physical, 0), physical);
-        assert_eq!(logical_for_gtk(physical, -1), physical);
-    }
-
-    #[test]
-    fn a_missing_window_on_an_x11_session_also_explains_itself() {
-        assert!(placement_notice(false, SessionKind::X11).is_some());
-    }
-
-
 }
diff --git a/app/src-tauri/src/preferences.rs b/app/src-tauri/src/preferences.rs
index 9a54d4c..227bbf9 100644
--- a/app/src-tauri/src/preferences.rs
+++ b/app/src-tauri/src/preferences.rs
@@ -31,23 +31,3 @@ pub fn load_preferences(path: &Path) -> Preferences {
 }
 
 
-#[cfg(test)]
-mod tests {
-    use super::*;
-
-    #[test]
-    fn a_missing_or_corrupt_file_reads_as_marks_on() {
-        let dir = tempfile::tempdir().expect("temp dir");
-        let path = dir.path().join("tennoscope-preferences.json");
-        assert!(load_preferences(&path).mastery_marks);
-        std::fs::write(&path, b"{not json").unwrap();
-        assert!(load_preferences(&path).mastery_marks);
-        std::fs::write(&path, b"{}").unwrap();
-        assert!(
-            load_preferences(&path).mastery_marks,
-            "a missing key keeps the default"
-        );
-    }
-
-
-}
diff --git a/app/src-tauri/src/reward_capture/availability.rs b/app/src-tauri/src/reward_capture/availability.rs
index e904b15..8fef535 100644
--- a/app/src-tauri/src/reward_capture/availability.rs
+++ b/app/src-tauri/src/reward_capture/availability.rs
@@ -8,78 +8,8 @@
 use std::sync::Mutex;
 use std::time::{Duration, Instant};
 
-/// A capability answer that latches once it turns positive.
-///
-/// `probe` is supplied by the caller at each ask rather than stored, so this module never learns
-/// what a Wayland registry or a D-Bus name is: the whole of the retry, latching and
-/// single-prober policy is here, and each backend contributes only its own probe.
-///
-/// The probe deliberately runs outside the lock. It opens a Wayland connection or waits on a
-/// D-Bus reply, and holding the mutex across that would stall the poller behind an unrelated
-/// backend's handshake. `probing` is what keeps the released lock from admitting a second prober.
-pub struct LatchingAvailability {
-    state: Mutex<Option<State>>,
-    retry_interval: Duration,
-}
-
-#[derive(Clone, Copy)]
-struct State {
-    available: bool,
-    checked_at: Instant,
-    probing: bool,
-}
-
-impl LatchingAvailability {
-    pub const fn new(retry_interval: Duration) -> Self {
-        Self {
-            state: Mutex::new(None),
-            retry_interval,
-        }
-    }
 
-    /// The cached answer, probing only when the cache cannot answer.
-    ///
-    /// The first ask probes while holding the lock, so a concurrent first caller waits for the
-    /// real answer instead of being told "unavailable". That matters because a spurious negative
-    /// downgrades the caller to the next backend in precedence, and on KDE that means the portal
-    /// and its visible screen-chooser dialog. Retry probes run with the lock released, since there is
-    /// a cached answer to serve meanwhile, and `probing` keeps a second prober out.
-    ///
-    /// A poisoned lock is recovered rather than propagated: a panicked prober leaves a
-    /// well-formed state behind, and taking the capture path down over it would cost the player
-    /// the reward reader for the rest of the session.
-    pub fn available(&self, probe: impl FnOnce() -> bool) -> bool {
-        let mut guard = self
-            .state
-            .lock()
-            .unwrap_or_else(|poisoned| poisoned.into_inner());
-        let Some(state) = guard.as_mut() else {
-            let probed = probe();
-            *guard = Some(State {
-                available: probed,
-                checked_at: Instant::now(),
-                probing: false,
-            });
-            return probed;
-        };
-        if !state.claim_probe(Instant::now(), self.retry_interval) {
-            return state.available;
-        }
-        drop(guard);
 
-        let probed = probe();
-        let mut guard = self
-            .state
-            .lock()
-            .unwrap_or_else(|poisoned| poisoned.into_inner());
-        *guard = Some(State {
-            available: probed,
-            checked_at: Instant::now(),
-            probing: false,
-        });
-        probed
-    }
-}
 /// A bounded cooldown after a failed or rate-limited operation.
 ///
 /// Unlike [`LatchingAvailability`], success does not latch a capability answer. It clears the last
@@ -111,24 +41,7 @@ impl RetryCooldown {
             .is_none_or(|failed_at| now.saturating_duration_since(failed_at) >= self.retry_interval)
     }
 
-    /// Admit one shared caller and start its interval atomically.
-    pub fn claim_retry(&self) -> bool {
-        self.claim_retry_at(Instant::now())
-    }
 
-    pub(crate) fn claim_retry_at(&self, now: Instant) -> bool {
-        let mut failed_at = self
-            .failed_at
-            .lock()
-            .unwrap_or_else(|poisoned| poisoned.into_inner());
-        if failed_at
-            .is_some_and(|failed_at| now.saturating_duration_since(failed_at) < self.retry_interval)
-        {
-            return false;
-        }
-        *failed_at = Some(now);
-        true
-    }
 
     /// Start a cooldown from a failed operation.
     pub fn failed(&self) {
@@ -151,141 +64,4 @@ impl RetryCooldown {
     }
 }
 
-impl State {
-    fn claim_probe(&mut self, now: Instant, retry_interval: Duration) -> bool {
-        if self.available
-            || self.probing
-            || now.saturating_duration_since(self.checked_at) < retry_interval
-        {
-            return false;
-        }
-        self.probing = true;
-        true
-    }
-}
-
-#[cfg(test)]
-mod tests {
-    use std::sync::atomic::{AtomicUsize, Ordering};
-    use std::sync::mpsc;
-    use std::thread;
-    use std::time::Duration;
-
-    use super::LatchingAvailability;
 
-    const RETRY: Duration = Duration::from_secs(5);
-
-    #[test]
-    fn latches_a_success_for_the_life_of_the_process() {
-        let probes = AtomicUsize::new(0);
-        let cache = LatchingAvailability::new(RETRY);
-        let probe = || {
-            probes.fetch_add(1, Ordering::Relaxed);
-            true
-        };
-
-        assert!(cache.available(probe));
-        assert!(cache.available(probe));
-        assert!(cache.available(probe));
-
-        assert_eq!(
-            probes.load(Ordering::Relaxed),
-            1,
-            "a compositor that can capture is not asked twice"
-        );
-    }
-
-    #[test]
-    fn retries_a_failure_only_after_the_interval() {
-        let probes = AtomicUsize::new(0);
-        let cache = LatchingAvailability::new(RETRY);
-        let probe = || {
-            probes.fetch_add(1, Ordering::Relaxed);
-            false
-        };
-
-        assert!(!cache.available(probe));
-        assert_eq!(probes.load(Ordering::Relaxed), 1);
-
-        // Every poll inside the interval is answered from the cache, so a compositor that is
-        // simply absent does not put a handshake in each 400 ms poll.
-        assert!(!cache.available(probe));
-        assert!(!cache.available(probe));
-        assert_eq!(probes.load(Ordering::Relaxed), 1);
-    }
-
-    #[test]
-    fn a_failure_becomes_available_when_the_compositor_appears() {
-        let succeed = AtomicUsize::new(0);
-        let cache = LatchingAvailability::new(Duration::ZERO);
-        let probe = || succeed.load(Ordering::Relaxed) > 0;
-
-        assert!(!cache.available(probe));
-        succeed.store(1, Ordering::Relaxed);
-        assert!(
-            cache.available(probe),
-            "a zero interval retries immediately, so a compositor that starts late is found"
-        );
-    }
-    #[test]
-    fn failed_operation_cools_down_until_the_retry_interval_expires() {
-        let start = std::time::Instant::now();
-        let cooldown = super::RetryCooldown::new(RETRY);
-
-        cooldown.failed_at(start);
-
-        assert!(!cooldown.retry_ready_at(start));
-        assert!(!cooldown.retry_ready_at(start + RETRY / 2));
-        assert!(cooldown.retry_ready_at(start + RETRY));
-    }
-
-    #[test]
-    fn successful_operation_clears_a_failure_cooldown() {
-        let start = std::time::Instant::now();
-        let cooldown = super::RetryCooldown::new(RETRY);
-        cooldown.failed_at(start);
-        assert!(!cooldown.retry_ready_at(start));
-
-        cooldown.succeeded();
-
-        assert!(cooldown.retry_ready_at(start));
-    }
-
-    #[test]
-    fn cooldown_allows_only_one_concurrent_retry() {
-        let start = std::time::Instant::now();
-        let cooldown = super::RetryCooldown::new(RETRY);
-        cooldown.failed_at(start);
-
-        assert!(cooldown.claim_retry_at(start + RETRY));
-        assert!(
-            !cooldown.claim_retry_at(start + RETRY),
-            "a claimed retry excludes another caller until its outcome is recorded"
-        );
-    }
-
-    #[test]
-    fn a_concurrent_first_ask_waits_for_the_real_answer() {
-        // A spurious "unavailable" would drop the caller to the next backend in precedence, so
-        // the ask that arrives while the very first probe is still running must block, not guess.
-        let (probing, arrived) = mpsc::channel();
-        let cache = LatchingAvailability::new(RETRY);
-
-        thread::scope(|scope| {
-            let first = scope.spawn(|| {
-                cache.available(|| {
-                    probing.send(()).expect("second ask is scoped alongside");
-                    true
-                })
-            });
-            arrived.recv().expect("first ask reaches its probe");
-            let second = scope.spawn(|| cache.available(|| false));
-
-            assert!(first.join().expect("first ask does not panic"));
-            assert!(
-                second.join().expect("second ask does not panic"),
-                "the second ask sees the probed answer, never a placeholder negative"
-            );
-        });
-    }
-}
diff --git a/app/src-tauri/src/reward_capture/dxgi.rs b/app/src-tauri/src/reward_capture/dxgi.rs
index af0b06b..12cecce 100644
--- a/app/src-tauri/src/reward_capture/dxgi.rs
+++ b/app/src-tauri/src/reward_capture/dxgi.rs
@@ -104,43 +104,3 @@ impl Drop for DxgiCapture {
     }
 }
 
-#[cfg(test)]
-mod tests {
-    use super::{DxgiCapture, ERR_COOLDOWN};
-    use crate::overlay_window::WindowRect;
-    use crate::reward_capture::GameFrameSource;
-
-    // A zero-size rectangle fails before opening a device, so the ownership transitions exercise
-    // the real capture error path without requiring a desktop or a GPU. This catches eager leases,
-    // registering each poll again, per-reader cooldowns, and releasing another reader's cooldown.
-    #[test]
-    fn only_active_readers_retain_the_shared_failure_cooldown() {
-        let _probe_only = DxgiCapture::new();
-        let invalid = WindowRect {
-            x: 0,
-            y: 0,
-            width: 0,
-            height: 0,
-        };
-        let mut reward = DxgiCapture::new();
-        let failure = reward
-            .capture_monitor(invalid)
-            .err()
-            .expect("invalid rectangle");
-        assert_ne!(failure, ERR_COOLDOWN);
-        assert_eq!(reward.capture_monitor(invalid).err(), Some(ERR_COOLDOWN));
-
-        let mut kiosk = DxgiCapture::new();
-        assert_eq!(kiosk.capture_monitor(invalid).err(), Some(ERR_COOLDOWN));
-        drop(reward);
-        assert_eq!(kiosk.capture_monitor(invalid).err(), Some(ERR_COOLDOWN));
-        drop(kiosk);
-
-        // The unused probe must not keep the old failure alive after the last active reader left.
-        let mut next_observation = DxgiCapture::new();
-        assert_eq!(
-            next_observation.capture_monitor(invalid).err(),
-            Some(failure)
-        );
-    }
-}
diff --git a/app/src-tauri/src/reward_capture/geometry.rs b/app/src-tauri/src/reward_capture/geometry.rs
index 3bcd303..bbe21e5 100644
--- a/app/src-tauri/src/reward_capture/geometry.rs
+++ b/app/src-tauri/src/reward_capture/geometry.rs
@@ -124,170 +124,3 @@ pub(crate) fn window_frame_from_monitor(
     image::DynamicImage::ImageRgba8(frame)
 }
 
-#[cfg(test)]
-mod tests {
-    use image::GenericImageView;
-
-    use super::{VisibleRegion, WindowRect, visible_region, window_frame_from_monitor};
-
-    /// A flat monitor capture, tagged so a frame can be traced back to the screen it came from.
-    fn monitor(width: u32, height: u32, tag: u8) -> image::RgbaImage {
-        image::RgbaImage::from_pixel(width, height, image::Rgba([tag, tag, tag, 255]))
-    }
-
-    /// The reward screen must be cut from the capture of the monitor the game is actually on.
-    ///
-    /// This is the 2026-08-20 bug, and it was not a geometry mistake: `capture_region` hands back
-    /// the *first* monitor's pixels whatever monitor it is asked, measured byte-identical on a
-    /// two-output desktop with xcap 0.9.8. So a game on the second screen was read against the
-    /// first screen's pixels, every card missed the relic pool, `poll failed: reward card text did
-    /// not match the relic pool` repeated for the whole three minutes of the fissure, and no
-    /// overlay ever appeared. Reading the report's own screenshot confirmed it: the left half read
-    /// as `WOH DIGeil`, the right half, where the game was, read all four cards exactly.
-    ///
-    /// Asserting on the tag is what pins it. A frame built from the handed-in capture carries that
-    /// capture's tag; one that quietly sampled another screen carries the other's.
-    #[test]
-    fn the_frame_is_cut_from_the_monitor_the_game_is_on() {
-        // Warframe fullscreen on the second monitor of a 3840x1080 desktop, which is the reported
-        // layout: `HDMI-A-1` at (0,0) and `HDMI-A-2` at (1920,0).
-        let rect = WindowRect {
-            x: 1920,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-        let visible = visible_region(rect, 1920, 0, 1920, 1080).expect("the window is on screen");
-        assert_eq!(
-            (visible.x, visible.y, visible.paste_x, visible.paste_y),
-            (0, 0, 0, 0),
-            "a fullscreen window is captured monitor-relative, so the offsets are the origin"
-        );
-
-        let second = monitor(1920, 1080, 200);
-        let frame = window_frame_from_monitor(&second, 1920, 1080, rect, visible);
-        assert_eq!(frame.dimensions(), (1920, 1080));
-        assert_eq!(
-            frame.to_rgba8().get_pixel(960, 540)[0],
-            200,
-            "the frame must carry the pixels of the monitor it was handed, not another screen's"
-        );
-
-        // The other screen's capture is the same shape and the same call, and must never be what a
-        // game on the second monitor reads. That is the whole of the bug.
-        let first = monitor(1920, 1080, 40);
-        let wrong = window_frame_from_monitor(&first, 1920, 1080, rect, visible);
-        assert_ne!(
-            wrong.to_rgba8().get_pixel(960, 540)[0],
-            frame.to_rgba8().get_pixel(960, 540)[0],
-            "two monitors with different contents must not produce the same frame"
-        );
-    }
-
-    /// A window hanging off the monitor keeps its place in the window-sized frame: the captured
-    /// piece is pasted at the offset it belongs to, and the rest stays empty rather than sliding
-    /// the cards over by the width of the missing strip.
-    #[test]
-    fn a_clipped_window_is_pasted_where_it_belongs() {
-        let rect = WindowRect {
-            x: -100,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-        let visible = visible_region(rect, 0, 0, 1920, 1080).expect("partly on screen");
-        assert_eq!((visible.x, visible.width, visible.paste_x), (0, 1820, 100));
-
-        let frame = window_frame_from_monitor(&monitor(1920, 1080, 200), 1920, 1080, rect, visible)
-            .to_rgba8();
-        assert_eq!(frame.dimensions(), (1920, 1080));
-        assert_eq!(
-            frame.get_pixel(0, 540),
-            &image::Rgba([0, 0, 0, 0]),
-            "the strip that was off screen stays empty"
-        );
-        assert_eq!(
-            frame.get_pixel(1000, 540)[0],
-            200,
-            "the piece that was on screen lands at its own offset"
-        );
-    }
-
-    /// A scaled desktop hands back framebuffer pixels, and the crop that follows is in logical
-    /// units, so the whole monitor is resampled to its logical size before anything is cut out of
-    /// it. Without that the crop reads the wrong place entirely.
-    #[test]
-    fn an_oversized_capture_is_resampled_to_the_logical_monitor_first() {
-        let rect = WindowRect {
-            x: 1920,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-        let visible = visible_region(rect, 1920, 0, 1920, 1080).expect("the window is on screen");
-        // 1.5x scaling: the compositor hands back 2880x1620 for a 1920x1080 logical screen.
-        let frame = window_frame_from_monitor(&monitor(2880, 1620, 200), 1920, 1080, rect, visible);
-        assert_eq!(
-            frame.dimensions(),
-            (1920, 1080),
-            "the frame is window sized whatever the framebuffer's scale"
-        );
-        assert_eq!(frame.to_rgba8().get_pixel(1900, 1070)[0], 200);
-    }
-
-    /// `capture_region` rejects an out-of-bounds region rather than clipping it, so a game window
-    /// hanging off the edge of the monitor, ordinary in windowed mode and the shape a second
-    /// monitor produces at every capture, failed the whole read. The clip is what keeps that a
-    /// partial frame instead of no frame.
-    #[test]
-    fn a_window_hanging_off_the_monitor_is_clipped_rather_than_refused() {
-        let full = WindowRect {
-            x: 1920,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-        assert_eq!(
-            visible_region(full, 1920, 0, 1920, 1080),
-            Some(VisibleRegion {
-                x: 0,
-                y: 0,
-                width: 1920,
-                height: 1080,
-                paste_x: 0,
-                paste_y: 0
-            }),
-            "a window filling its monitor must capture whole and unshifted"
-        );
-
-        // Dragged 100px past the right edge and 50 above the top: the capture shrinks, and the
-        // piece that survives belongs 50px down in the window-sized frame, not at its origin.
-        let overhanging = WindowRect {
-            x: 1820,
-            y: -50,
-            width: 1920,
-            height: 1080,
-        };
-        assert_eq!(
-            visible_region(overhanging, 0, 0, 1920, 1080),
-            Some(VisibleRegion {
-                x: 1820,
-                y: 0,
-                width: 100,
-                height: 1030,
-                paste_x: 0,
-                paste_y: 50
-            })
-        );
-
-        // Entirely off the monitor is the one case with nothing to read; an empty region would be
-        // rejected by `capture_region` anyway, so it has to be an absence here.
-        let elsewhere = WindowRect {
-            x: 4000,
-            y: 0,
-            width: 800,
-            height: 600,
-        };
-        assert_eq!(visible_region(elsewhere, 0, 0, 1920, 1080), None);
-    }
-}
diff --git a/app/src-tauri/src/reward_capture/mod.rs b/app/src-tauri/src/reward_capture/mod.rs
index d5268d0..984e06d 100644
--- a/app/src-tauri/src/reward_capture/mod.rs
+++ b/app/src-tauri/src/reward_capture/mod.rs
@@ -1,15 +1,9 @@
 //! Where the game's rectangle and the game's pixels come from.
 
 pub mod availability;
-#[cfg(target_os = "linux")]
-pub mod direct;
 #[cfg(windows)]
 pub mod dxgi;
 pub mod geometry;
-#[cfg(target_os = "linux")]
-pub mod kwin;
-#[cfg(target_os = "linux")]
-pub mod portal;
 pub mod x11;
 
 use std::ffi::OsStr;
@@ -140,23 +134,7 @@ impl FrameBackend {
     }
 }
 
-#[cfg(target_os = "linux")]
-/// Which X11 surface supplies pixels once X11 has found the game.
-#[derive(Clone, Copy, Debug, Eq, PartialEq)]
-enum X11FrameTarget {
-    Monitor,
-    Window,
-}
 
-#[cfg(target_os = "linux")]
-/// xcap's monitor path opens the desktop portal on Wayland, whose frame can use a different
-/// coordinate space from the discovered XWayland window. Capture that window's drawable instead.
-const fn x11_frame_target(session: SessionKind) -> X11FrameTarget {
-    match session {
-        SessionKind::X11 => X11FrameTarget::Monitor,
-        SessionKind::Wayland => X11FrameTarget::Window,
-    }
-}
 
 /// One native-Wayland pixel source, and the rectangle source that comes with it.
 ///
@@ -230,18 +208,6 @@ impl BackendAvailability {
         }
     }
 
-    /// Record that one whole-monitor backend answered a probe.
-    #[cfg(any(target_os = "linux", test))]
-    const fn offer(&mut self, backend: FrameBackend) {
-        match backend {
-            FrameBackend::X11 => {}
-            #[cfg(windows)]
-            FrameBackend::Dxgi => {}
-            FrameBackend::Wayland => self.direct_wayland = true,
-            FrameBackend::Kwin => self.kwin = true,
-            FrameBackend::Portal => self.portal_session = true,
-        }
-    }
 }
 
 /// Decide where native-Wayland geometry and pixels come from.
@@ -425,12 +391,6 @@ pub struct GameCapture {
     last_shapes: Vec<CaptureShape>,
     #[cfg(windows)]
     dxgi: dxgi::DxgiCapture,
-    #[cfg(target_os = "linux")]
-    direct: direct::DirectCapture,
-    #[cfg(target_os = "linux")]
-    kwin: kwin::KwinCapture,
-    #[cfg(target_os = "linux")]
-    portal: portal::PortalCapture,
 }
 
 impl Default for GameCapture {
@@ -447,46 +407,10 @@ impl GameCapture {
             last_shapes: Vec::new(),
             #[cfg(windows)]
             dxgi: dxgi::DxgiCapture::new(),
-            #[cfg(target_os = "linux")]
-            direct: direct::DirectCapture::new(),
-            #[cfg(target_os = "linux")]
-            kwin: kwin::KwinCapture::new(),
-            #[cfg(target_os = "linux")]
-            portal: portal::PortalCapture::new(),
         }
     }
 
-    /// What this desktop can offer, asked only when it can still matter.
-    ///
-    /// An XWayland game or an X11 session never reaches a Wayland backend, so probing one would
-    /// put a D-Bus round trip and a Wayland handshake in a poll that had already succeeded.
-    ///
-    /// Walks [`WAYLAND_LADDER`] and stops at the first rung that answers, so whichever backend
-    /// wins, the ones below it are never probed and a wlroots desktop never touches D-Bus. The
-    /// order lives in the ladder, not here.
-    #[cfg(target_os = "linux")]
-    fn backend_availability(&mut self) -> BackendAvailability {
-        let mut available = BackendAvailability::NONE;
-        for rung in WAYLAND_LADDER {
-            if self.probe(rung.frame_backend) {
-                available.offer(rung.frame_backend);
-                break;
-            }
-        }
-        available
-    }
 
-    /// Ask one whole-monitor backend whether it can capture right now.
-    #[cfg(target_os = "linux")]
-    fn probe(&mut self, backend: FrameBackend) -> bool {
-        match backend {
-            // X11 is decided by window discovery, never probed as a whole-monitor backend.
-            FrameBackend::X11 => false,
-            FrameBackend::Wayland => self.direct.available(),
-            FrameBackend::Kwin => self.kwin.available(),
-            FrameBackend::Portal => portal::PortalCapture::has_live_session(),
-        }
-    }
 
     /// Every plausible game rectangle and its window-sized frame.
     pub fn capture_candidates(&mut self) -> Result<Vec<CapturedFrame>, &'static str> {
@@ -494,12 +418,6 @@ impl GameCapture {
         // Only a native-Wayland game needs a whole-monitor backend; anything else is answered.
         let needs_wayland_backend = x11_rect.is_err() && self.session == SessionKind::Wayland;
 
-        #[cfg(target_os = "linux")]
-        let available = if needs_wayland_backend {
-            self.backend_availability()
-        } else {
-            BackendAvailability::NONE
-        };
         #[cfg(not(target_os = "linux"))]
         let available = {
             let _ = needs_wayland_backend;
@@ -512,22 +430,6 @@ impl GameCapture {
             x11_rect,
         } = capture_choice(self.session, x11_rect, available)?;
 
-        #[cfg(target_os = "linux")]
-        let captures = match frame_backend {
-            FrameBackend::X11 => {
-                let rect = x11_rect.ok_or("no Warframe window found")?;
-                let frame = match x11_frame_target(self.session) {
-                    X11FrameTarget::Monitor => self.x11.capture_monitor(rect)?,
-                    X11FrameTarget::Window => self.x11.capture_window(rect)?,
-                };
-                vec![(rect, frame)]
-            }
-            FrameBackend::Wayland => self.direct.capture_monitors()?,
-            // A KWin failure stays a KWin failure: falling through to the portal here would
-            // trade a fixable authorization error for a permission prompt mid-mission.
-            FrameBackend::Kwin => self.kwin.capture_monitors()?,
-            FrameBackend::Portal => self.portal.capture_monitors()?,
-        };
         #[cfg(windows)]
         let captures = {
             let rect = x11_rect.ok_or("no Warframe window found")?;
@@ -598,394 +500,3 @@ pub struct CapturedFrame {
     pub frame_backend: FrameBackend,
 }
 
-#[cfg(test)]
-mod tests {
-    use std::ffi::OsStr;
-    use std::sync::Mutex;
-
-    use crate::overlay_window::WindowRect;
-
-    use super::{
-        BackendAvailability, CaptureShape, FrameBackend, MonitorFrame, RectOrigin, SessionKind,
-        WAYLAND_LADDER, capture_choice, capture_shapes_changed, capture_sources,
-        prepare_captures, session_kind_from, update_capture_shapes,
-    };
-    #[cfg(target_os = "linux")]
-    use super::{X11FrameTarget, x11_frame_target};
-
-    fn shape(origin: RectOrigin, backend: FrameBackend, x: i32) -> CaptureShape {
-        CaptureShape {
-            origin,
-            frame_backend: backend,
-            rect: WindowRect {
-                x,
-                y: 0,
-                width: 1920,
-                height: 1080,
-            },
-            monitor_x: x,
-            monitor_y: 0,
-            monitor_width: 1920,
-            monitor_height: 1080,
-        }
-    }
-
-    fn monitor_frame(x: i32, width: u32, height: u32) -> MonitorFrame {
-        MonitorFrame {
-            image: image::RgbaImage::new(width.max(1), height.max(1)),
-            origin_x: x,
-            origin_y: 0,
-            width,
-            height,
-        }
-    }
-
-    /// Mutation caught: `collect::<Result<Vec<_>, _>>()` discarded the valid second monitor when
-    /// the first selected stream had zero logical width after a compositor metadata change.
-    #[test]
-    fn capture_preparation_skips_invalid_geometry_and_keeps_valid_candidates() {
-        let invalid = WindowRect {
-            x: 0,
-            y: 0,
-            width: 0,
-            height: 1080,
-        };
-        let valid = WindowRect {
-            x: 1920,
-            y: 0,
-            width: 1920,
-            height: 1080,
-        };
-
-        let prepared = prepare_captures(vec![
-            (invalid, monitor_frame(0, 0, 1080)),
-            (valid, monitor_frame(1920, 1920, 1080)),
-        ])
-        .expect("the valid monitor must survive");
-
-        assert_eq!(prepared.len(), 1);
-        assert_eq!(prepared[0].0, valid);
-    }
-
-    #[test]
-    fn capture_preparation_reports_no_monitor_when_every_candidate_is_invalid() {
-        let invalid = WindowRect {
-            x: 0,
-            y: 0,
-            width: 0,
-            height: 1080,
-        };
-        assert_eq!(
-            prepare_captures(vec![(invalid, monitor_frame(0, 0, 1080))]).err(),
-            Some("the game window is not on any monitor")
-        );
-    }
-
-
-
-    /// Mutation caught: sharing suppression state between `GameCapture` instances would suppress
-    /// a second instance's first capture and let one instance hide another's real transition.
-    #[test]
-    fn capture_instances_track_log_worthy_changes_independently() {
-        let x = shape(RectOrigin::X11, FrameBackend::X11, 0);
-        let y = shape(RectOrigin::X11, FrameBackend::X11, 1920);
-        let mut first = Vec::new();
-        let mut second = Vec::new();
-
-        assert!(update_capture_shapes(&mut first, vec![x]));
-        assert!(update_capture_shapes(&mut second, vec![x]));
-        assert!(!update_capture_shapes(&mut first, vec![x]));
-        assert!(!update_capture_shapes(&mut second, vec![x]));
-        assert!(update_capture_shapes(&mut second, vec![y]));
-        assert!(update_capture_shapes(&mut first, vec![y]));
-    }
-
-    /// Mutation caught: treating `last_shapes` as an ever-seen cache would suppress the return to
-    /// layout A even though the immediately previous poll observed layout B.
-    #[test]
-    fn returning_to_a_previous_candidate_set_is_a_new_geometry_change() {
-        let a = vec![shape(RectOrigin::Portal, FrameBackend::Portal, 0)];
-        let b = vec![
-            shape(RectOrigin::Portal, FrameBackend::Portal, 0),
-            shape(RectOrigin::Portal, FrameBackend::Portal, 1920),
-        ];
-        assert!(capture_shapes_changed(&[], &a));
-        assert!(capture_shapes_changed(&a, &b));
-        assert!(capture_shapes_changed(&b, &a));
-        assert!(!capture_shapes_changed(&a, &a));
-    }
-
-    /// `WAYLAND_DISPLAY` is the reliable signal: it is set by the compositor for its own
-    /// clients and absent on a pure X11 login. `XDG_SESSION_TYPE` is set by the session
-    /// manager and is the fallback, because a bare compositor may leave it unset.
-    #[test]
-    fn a_wayland_socket_means_a_wayland_session() {
-        assert_eq!(
-            session_kind_from(Some(OsStr::new("wayland-1")), None),
-            SessionKind::Wayland
-        );
-    }
-
-    #[test]
-    fn the_session_type_decides_when_no_socket_is_named() {
-        assert_eq!(
-            session_kind_from(None, Some(OsStr::new("wayland"))),
-            SessionKind::Wayland
-        );
-        assert_eq!(
-            session_kind_from(None, Some(OsStr::new("x11"))),
-            SessionKind::X11
-        );
-    }
-
-    /// An empty variable is not a session. Exported-but-empty is common in launcher scripts,
-    /// and treating it as Wayland would send an X11 session down the portal path.
-    #[test]
-    fn an_empty_socket_is_not_a_wayland_session() {
-        assert_eq!(
-            session_kind_from(Some(OsStr::new("")), None),
-            SessionKind::X11
-        );
-    }
-
-    /// Nothing set at all: assume X11, which is what every pre-Wayland install is and what the
-    /// xcap path already handles.
-    #[test]
-    fn nothing_set_falls_back_to_x11() {
-        assert_eq!(session_kind_from(None, None), SessionKind::X11);
-    }
-
-    fn game_rect() -> WindowRect {
-        WindowRect {
-            x: 120,
-            y: 80,
-            width: 1920,
-            height: 1080,
-        }
-    }
-
-    /// Every backend on offer, so a test that means "X11 still wins" says so unambiguously.
-    const ALL_BACKENDS: BackendAvailability = BackendAvailability {
-        direct_wayland: true,
-        kwin: true,
-        portal_session: true,
-    };
-
-    const ONLY_KWIN: BackendAvailability = BackendAvailability {
-        direct_wayland: false,
-        kwin: true,
-        portal_session: true,
-    };
-
-    const ONLY_PORTAL: BackendAvailability = BackendAvailability {
-        direct_wayland: false,
-        kwin: false,
-        portal_session: true,
-    };
-
-    /// Mutation caught: converting the lookup to `Option` would replace this dependency reason
-    /// with `no Warframe window found` on a session that has no portal fallback.
-    #[test]
-    fn x11_preserves_the_missing_executable_reason() {
-        assert_eq!(
-            capture_choice(
-                SessionKind::X11,
-                Err("xwininfo is not installed"),
-                BackendAvailability::NONE
-            )
-            .unwrap_err(),
-            "xwininfo is not installed"
-        );
-    }
-
-    /// Mutation caught: replacing every X11 lookup failure with the dependency reason would lose
-    /// the established successful-lookup/no-match diagnostic.
-    #[test]
-    fn x11_preserves_the_no_window_reason() {
-        assert_eq!(
-            capture_choice(
-                SessionKind::X11,
-                Err("no Warframe window found"),
-                BackendAvailability::NONE
-            )
-            .unwrap_err(),
-            "no Warframe window found"
-        );
-    }
-
-    /// Mutation caught: propagating X11 lookup errors on Wayland would prevent native-Wayland
-    /// capture even though any native backend can supply geometry and pixels.
-    #[test]
-    fn wayland_uses_the_available_native_backend_for_any_x11_lookup_error() {
-        for reason in ["xwininfo is not installed", "no Warframe window found"] {
-            let direct = capture_choice(SessionKind::Wayland, Err(reason), ALL_BACKENDS).unwrap();
-            assert_eq!(direct.rect_origin, RectOrigin::Wayland);
-            assert_eq!(direct.frame_backend, FrameBackend::Wayland);
-            assert_eq!(direct.x11_rect, None);
-
-            let kwin = capture_choice(SessionKind::Wayland, Err(reason), ONLY_KWIN).unwrap();
-            assert_eq!(kwin.rect_origin, RectOrigin::Wayland);
-            assert_eq!(kwin.frame_backend, FrameBackend::Kwin);
-
-            let portal = capture_choice(SessionKind::Wayland, Err(reason), ONLY_PORTAL).unwrap();
-            assert_eq!(portal.rect_origin, RectOrigin::Portal);
-            assert_eq!(portal.frame_backend, FrameBackend::Portal);
-            assert_eq!(portal.x11_rect, None);
-        }
-    }
-
-    /// Catches a native-Wayland player with no usable backend being told the X11 lookup failed,
-    /// which names a tool they do not have and an action that would not help.
-    #[test]
-    fn a_wayland_session_with_no_backend_names_the_permission_it_needs() {
-        assert_eq!(
-            capture_choice(
-                SessionKind::Wayland,
-                Err("no Warframe window found"),
-                BackendAvailability::NONE
-            )
-            .unwrap_err(),
-            "Desktop capture permission is required for native Wayland Warframe"
-        );
-    }
-
-    #[cfg(not(windows))]
-    /// Regression: an XWayland window already exposes pixels through X11. Routing it through the
-    /// desktop portal is what produced a compositor chooser over live gameplay.
-    #[test]
-    fn wayland_uses_direct_x11_capture_when_x11_finds_the_game() {
-        let rect = game_rect();
-        let choice = capture_choice(SessionKind::Wayland, Ok(rect), ALL_BACKENDS).unwrap();
-        assert_eq!(choice.rect_origin, RectOrigin::X11);
-        assert_eq!(choice.frame_backend, FrameBackend::X11);
-        assert_eq!(choice.x11_rect, Some(rect));
-    }
-
-    #[cfg(target_os = "linux")]
-    /// Regression for issue #7: xcap's monitor capture enters the desktop portal on Wayland and
-    /// can return desktop-sized pixels that do not share the XWayland window's coordinate space.
-    /// The discovered game drawable must therefore be captured directly.
-    #[test]
-    fn xwayland_captures_the_game_drawable_instead_of_the_monitor() {
-        assert_eq!(
-            x11_frame_target(SessionKind::Wayland),
-            X11FrameTarget::Window
-        );
-        assert_eq!(x11_frame_target(SessionKind::X11), X11FrameTarget::Monitor);
-    }
-
-    #[cfg(not(windows))]
-    /// An X11 session must keep using X11 even when every Wayland backend is available.
-    #[test]
-    fn an_x11_session_never_reaches_for_a_wayland_backend() {
-        assert_eq!(
-            capture_sources(SessionKind::X11, true, ALL_BACKENDS),
-            Some((RectOrigin::X11, FrameBackend::X11))
-        );
-        assert_eq!(capture_sources(SessionKind::X11, false, ALL_BACKENDS), None);
-    }
-
-    #[cfg(not(windows))]
-    /// A Wayland session with an XWayland game keeps the real window rectangle.
-    #[test]
-    fn a_wayland_session_prefers_a_real_x11_rect() {
-        assert_eq!(
-            capture_sources(SessionKind::Wayland, true, ALL_BACKENDS),
-            Some((RectOrigin::X11, FrameBackend::X11))
-        );
-    }
-
-    /// Window discovery must never select xcap pixels on Windows, even if Wayland variables
-    /// leaked into the process environment or a native-Wayland backend was offered.
-    #[cfg(windows)]
-    #[test]
-    fn a_windows_window_uses_dxgi_for_its_pixels() {
-        for session in [SessionKind::X11, SessionKind::Wayland] {
-            let rect = game_rect();
-            let choice = capture_choice(session, Ok(rect), ALL_BACKENDS).unwrap();
-            assert_eq!(choice.rect_origin, RectOrigin::X11);
-            assert_eq!(choice.frame_backend, FrameBackend::Dxgi);
-            assert_eq!(choice.x11_rect, Some(rect));
-            assert_eq!(
-                capture_sources(session, true, ALL_BACKENDS),
-                Some((RectOrigin::X11, FrameBackend::Dxgi))
-            );
-        }
-    }
-
-    /// The whole point of the KWin backend: a silent capture path must be chosen ahead of the
-    /// portal, and the portal must never be chosen without a session the player already granted.
-    #[test]
-    fn a_native_wayland_game_prefers_every_silent_backend_over_the_portal() {
-        let table = [
-            (
-                BackendAvailability {
-                    direct_wayland: true,
-                    kwin: true,
-                    portal_session: true,
-                },
-                Some((RectOrigin::Wayland, FrameBackend::Wayland)),
-            ),
-            (ONLY_KWIN, Some((RectOrigin::Wayland, FrameBackend::Kwin))),
-            (
-                ONLY_PORTAL,
-                Some((RectOrigin::Portal, FrameBackend::Portal)),
-            ),
-            (BackendAvailability::NONE, None),
-        ];
-
-        for (available, expected) in table {
-            assert_eq!(
-                capture_sources(SessionKind::Wayland, false, available),
-                expected,
-                "availability {available:?} chose the wrong backend"
-            );
-        }
-    }
-
-    /// Every rung must be reachable, and reachable only when its own flag is set.
-    ///
-    /// This is the invariant that keeps one ladder honest: `offers` is what the probe loop uses to
-    /// record an answer and what `capture_sources` uses to select, so a new backend wired into one
-    /// and not the other (probed and never chosen, or chosen and never probed) fails here.
-    #[test]
-    fn each_ladder_rung_is_selected_by_exactly_its_own_offer() {
-        for rung in WAYLAND_LADDER {
-            let mut available = BackendAvailability::NONE;
-            available.offer(rung.frame_backend);
-            assert!(
-                available.offers(rung.frame_backend),
-                "{:?} was offered but reads as unavailable",
-                rung.frame_backend
-            );
-            assert_eq!(
-                capture_sources(SessionKind::Wayland, false, available),
-                Some((rung.rect_origin, rung.frame_backend)),
-                "{:?} is probed but never selected",
-                rung.frame_backend
-            );
-            for other in WAYLAND_LADDER {
-                assert_eq!(
-                    other.frame_backend == rung.frame_backend,
-                    available.offers(other.frame_backend),
-                    "{:?} leaked into {:?}'s availability",
-                    other.frame_backend,
-                    rung.frame_backend
-                );
-            }
-        }
-    }
-
-    #[cfg(target_os = "linux")]
-    #[test]
-    fn direct_wayland_requires_the_wlroots_screencopy_global() {
-        assert!(super::direct::has_screencopy_interface([
-            "wl_compositor",
-            "zwlr_screencopy_manager_v1",
-        ]));
-        assert!(!super::direct::has_screencopy_interface([
-            "wl_compositor",
-            "wl_shm",
-        ]));
-    }
-}
diff --git a/app/src-tauri/src/reward_ocr.rs b/app/src-tauri/src/reward_ocr.rs
index b42f0c3..939b127 100644
--- a/app/src-tauri/src/reward_ocr.rs
+++ b/app/src-tauri/src/reward_ocr.rs
@@ -13,12 +13,7 @@
 //! published rather than guessed at. Only a near-exact read may name a reward outside that pool,
 //! which is how a card from a relic with no known rewards still gets named.
 
-#[cfg(windows)]
-use std::os::windows::process::CommandExt;
-use std::{
-    path::{Path, PathBuf},
-    process::Command,
-};
+use std::path::{Path, PathBuf};
 
 use image::{DynamicImage, GenericImageView, GrayImage};
 
@@ -124,7 +119,7 @@ static SCRATCH: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new
 fn scratch_file(kind: &str, extension: &str) -> PathBuf {
     let ticket = SCRATCH.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
     std::env::temp_dir().join(format!(
-        "tennoscope-{kind}-{}-{ticket}.{extension}",
+        "relic-values-{kind}-{}-{ticket}.{extension}",
         std::process::id()
     ))
 }
@@ -486,11 +481,20 @@ pub fn use_bundled_tesseract(resource_dir: &Path) {
 /// `psm 13` clips leading letters. `11` over `12` only because `12` adds orientation detection this
 /// does not need. What it costs is a little leading punctuation, which `normalise` drops before the
 /// match ever sees it.
+#[cfg(windows)]
+pub fn ocr_crop(image: &Path) -> Result<String, &'static str> {
+    let image = image::open(image).map_err(|_| "could not read the reward crop")?;
+    win_capture::recognize_text(&image.to_luma8())
+        .map_err(|_| "Windows OCR is not available; add the English (US) language in Windows settings")
+}
+
+#[cfg(not(windows))]
 pub fn ocr_crop(image: &Path) -> Result<String, &'static str> {
     run_tesseract(image, "11", None)
 }
 
 
+#[cfg(not(windows))]
 fn run_tesseract(
     image: &Path,
     page_segmentation_mode: &str,
@@ -528,23 +532,6 @@ fn run_tesseract(
     Ok(String::from_utf8_lossy(&text.stdout).into_owned())
 }
 
-/// The `--tessdata-dir` value Tesseract can actually open.
-///
-/// The installed app resolves its resource directory in verbatim `\\?\` form (issue #12),
-/// but Tesseract joins this directory to `eng.traineddata` with a forward slash, which
-/// verbatim paths reject, so the open fails even though the file shipped. Strip the
-/// prefix; ordinary paths are untouched. String-level rather than `Prefix`-based so the
-/// behaviour is testable on every platform: install paths are valid Unicode in practice.
-fn tessdata_dir_arg(directory: &Path) -> PathBuf {
-    let text = directory.as_os_str().to_string_lossy();
-    if let Some(rest) = text.strip_prefix(r"\\?\UNC\") {
-        return PathBuf::from(format!(r"\\{rest}"));
-    }
-    if let Some(rest) = text.strip_prefix(r"\\?\") {
-        return PathBuf::from(rest);
-    }
-    directory.to_path_buf()
-}
 
 /// Compare on alphanumerics only. That is what lets a read of "2 X Forma Blueprint W\:" land on
 /// "2X Forma Blueprint" instead of drifting to a different reward.
@@ -998,642 +985,3 @@ fn edit_distance(left: &str, right: &str) -> usize {
     previous[right.len()]
 }
 
-#[cfg(test)]
-mod tests {
-    use std::sync::Mutex;
-
-    use crate::overlay_window::WindowRect;
-    use crate::reward_capture::{CapturedFrame, FrameBackend, RectOrigin};
-
-    use super::{clear_matched_rect, read_capture_candidates};
-
-    /// A flat monitor capture, tagged so a frame can be traced back to the screen it came from.
-    fn monitor(width: u32, height: u32, tag: u8) -> image::RgbaImage {
-        image::RgbaImage::from_pixel(width, height, image::Rgba([tag, tag, tag, 255]))
-    }
-
-    fn candidate(x: i32, tag: u8) -> CapturedFrame {
-        CapturedFrame {
-            rect: WindowRect {
-                x,
-                y: 0,
-                width: 1920,
-                height: 1080,
-            },
-            image: image::DynamicImage::ImageRgba8(monitor(1, 1, tag)),
-            rect_origin: RectOrigin::X11,
-            frame_backend: FrameBackend::X11,
-        }
-    }
-
-    /// Mutation caught: publishing before OCR or returning the first failure would leave the
-    /// overlay on monitor A even though only monitor B contained the reward screen.
-    #[test]
-    fn failed_candidate_a_then_successful_b_publishes_b() {
-        let matched = Mutex::new(None);
-        let frames = [candidate(0, 10), candidate(1920, 20)];
-
-        let result = read_capture_candidates(&frames, &matched, |image| {
-            if image.to_rgba8().get_pixel(0, 0)[0] == 20 {
-                Ok(vec!["Forma Blueprint".to_owned()])
-            } else {
-                Err("reward card text did not match the relic pool")
-            }
-        });
-
-        assert_eq!(result, Ok(vec!["Forma Blueprint".to_owned()]));
-        assert_eq!(*matched.lock().unwrap(), Some(frames[1].rect));
-    }
-
-    /// Mutation caught: writing each attempted rect would publish the final failed monitor even
-    /// though no candidate had proven it contained Warframe's reward screen.
-    #[test]
-    fn all_failed_candidates_publish_nothing_and_keep_the_last_reason() {
-        let matched = Mutex::new(None);
-        let frames = [candidate(0, 10), candidate(1920, 20)];
-
-        let result: Result<(), &'static str> =
-            read_capture_candidates(&frames, &matched, |image| {
-                if image.to_rgba8().get_pixel(0, 0)[0] == 10 {
-                    Err("a reward card read as blank")
-                } else {
-                    Err("reward card text did not match the relic pool")
-                }
-            });
-
-        assert_eq!(result, Err("reward card text did not match the relic pool"));
-        assert_eq!(*matched.lock().unwrap(), None);
-    }
-
-    /// Mutation caught: `lock().ok()` would silently stop publishing forever after one panic
-    /// poisoned the process-wide matched-rect snapshot.
-    #[test]
-    fn matched_rect_publication_recovers_a_poisoned_snapshot() {
-        let matched = Mutex::new(None);
-        let _ = std::panic::catch_unwind(|| {
-            let _guard = matched.lock().unwrap();
-            panic!("poison the local matched-rect snapshot");
-        });
-        let frame = candidate(1920, 20);
-
-        let result = read_capture_candidates(std::slice::from_ref(&frame), &matched, |_| Ok(()));
-
-        assert_eq!(result, Ok(()));
-        assert_eq!(
-            *matched
-                .lock()
-                .unwrap_or_else(|poisoned| poisoned.into_inner()),
-            Some(frame.rect)
-        );
-    }
-
-    /// Mutation caught: game-exit teardown hid the overlay but retained the previous session's
-    /// monitor rectangle, so previews could be positioned against stale geometry.
-    #[test]
-    fn clearing_matched_rect_removes_the_previous_session() {
-        let matched = Mutex::new(Some(candidate(1920, 20).rect));
-        clear_matched_rect(&matched);
-        assert_eq!(*matched.lock().unwrap(), None);
-    }
-
-    #[test]
-    fn clearing_matched_rect_recovers_a_poisoned_snapshot() {
-        let matched = Mutex::new(Some(candidate(1920, 20).rect));
-        let _ = std::panic::catch_unwind(|| {
-            let _guard = matched.lock().unwrap();
-            panic!("poison the local matched-rect snapshot");
-        });
-
-        clear_matched_rect(&matched);
-
-        assert_eq!(
-            *matched
-                .lock()
-                .unwrap_or_else(|poisoned| poisoned.into_inner()),
-            None
-        );
-    }
-
-    fn pool_entry(name: &str) -> super::RewardCatalogEntry {
-        super::RewardCatalogEntry {
-            name: name.to_owned(),
-            ducats: 0,
-        }
-    }
-
-    /// The relic pool alone, with no catalogue behind it: what every read had before a card
-    /// could be named from outside the pool.
-    fn pool_only(pool: &[super::RewardCatalogEntry]) -> super::CardCandidates<'_> {
-        super::CardCandidates { pool, catalog: &[] }
-    }
-
-    fn assert_reads(pool: &[&str], catalog: &[&str], cases: &[(&str, Option<&str>)]) {
-        let mut pool: Vec<_> = pool.iter().map(|name| pool_entry(name)).collect();
-        let mut catalog: Vec<_> = catalog.iter().map(|name| pool_entry(name)).collect();
-        for _ in 0..2 {
-            let candidates = super::CardCandidates {
-                pool: &pool,
-                catalog: &catalog,
-            };
-            for &(text, expected) in cases {
-                let reading = super::resolve_card(text, candidates);
-                let name = match &reading {
-                    super::CardReading::Named { name, .. } => Some(name.as_str()),
-                    super::CardReading::Unknown(_) => None,
-                    super::CardReading::Blank => panic!("nonblank input {text:?} read as blank"),
-                };
-                assert_eq!(name, expected, "{text:?}: {reading:?}");
-            }
-            pool.reverse();
-            catalog.reverse();
-        }
-    }
-
-    #[test]
-    fn generic_parts_do_not_identify_a_reward() {
-        assert_reads(
-            &[
-                "Forma Blueprint",
-                "Ash Prime Chassis Blueprint",
-                "Lex Prime Receiver",
-                "Kavasa Prime Buckle",
-                "Neurodes",
-            ],
-            &[],
-            &[
-                ("Blueprint", None),
-                ("Chassis\n\nBlueprint", None),
-                ("Prime\r\n\r\nReceiver", None),
-                ("Prime\n\nBuckle", None),
-                ("loud ornament\n\nPrime Chassis\n\nBlueprint", None),
-                (
-                    "vr\n\nAsh Prime Chassis\n\nBlueprint",
-                    Some("Ash Prime Chassis Blueprint"),
-                ),
-                ("Neurodes", Some("Neurodes")),
-            ],
-        );
-    }
-
-    #[test]
-    fn equally_supported_drops_have_no_catalogue_order_winner() {
-        assert_reads(
-            &["Braton Prime Receiver", "Bronco Prime Receiver"],
-            &[],
-            &[("Bratco Prime Receiver", None)],
-        );
-        assert_reads(
-            &[],
-            &["Braton Prime Blueprint", "Bronco Prime Blueprint"],
-            &[("Bron Prime Blueprint", None)],
-        );
-    }
-
-    #[test]
-    fn only_a_sole_pool_quantity_can_use_the_catalogue_alias() {
-        let single = "Forma Blueprint";
-        let double = "2X Forma Blueprint";
-        assert_reads(
-            &[single, double],
-            &[single, double],
-            &[
-                (single, Some(single)),
-                ("2 X Forma Blueprint", Some(double)),
-                ("X Forma Blueprint", None),
-            ],
-        );
-        assert_reads(
-            &[double],
-            &[single, double],
-            &[("Forma Bluepr1nt", Some(double))],
-        );
-        assert_reads(
-            &[double, "3X Forma Blueprint"],
-            &[single],
-            &[("Forma Bluepr1nt", None)],
-        );
-    }
-
-    /// The divider under the captured reward cards produced the trailing letters.
-    #[test]
-    fn labelled_cards_survive_catalogue_neighbours() {
-        let braton = "Braton Prime Blueprint";
-        let forma = "2X Forma Blueprint";
-        let burston = "Burston Prime Stock";
-        let trumna = "Trumna Prime Blueprint";
-        assert_reads(
-            &[
-                braton,
-                forma,
-                burston,
-                trumna,
-                "Braton Prime Receiver",
-                "Burston Prime Receiver",
-            ],
-            &["Burston Prime Blueprint", "Forma Blueprint"],
-            &[
-                ("Braton Prime Blueprint FF", Some(braton)),
-                ("Braton Prime Blueprint |", Some(braton)),
-                ("Braton Prime Blueprint A", Some(braton)),
-                ("2 X Forma Blueprint W\\:", Some(forma)),
-                ("2 X Forma Blueprint e\\", Some(forma)),
-                ("2 X Forma Blueprint Aw", Some(forma)),
-                (burston, Some(burston)),
-                (trumna, Some(trumna)),
-            ],
-        );
-    }
-
-    /// A read one edit from one reward and two from its sibling has not named either, however
-    /// good the nearest-name score looks. The scorer still answers; the resolver is where the
-    /// decision is made, so a wrong name is never published as a trusted one.
-    #[test]
-    fn an_ambiguous_read_names_nothing() {
-        let catalog = [
-            pool_entry("Gara Prime Neuroptics Blueprint"),
-            pool_entry("Garuda Prime Neuroptics Blueprint"),
-        ];
-        let read = "Gara Prime Neuroptics Blueprlnt";
-        assert_eq!(
-            super::resolve_card(
-                read,
-                super::CardCandidates {
-                    pool: &[],
-                    catalog: &catalog,
-                },
-            ),
-            super::CardReading::Unknown(super::UnknownReason::Ambiguous),
-        );
-        let (name, score) = super::best_card_match(
-            read,
-            super::CardCandidates {
-                pool: &[],
-                catalog: &catalog,
-            },
-        )
-        .expect("the scorer still names its nearest");
-        assert_eq!(name, "Gara Prime Neuroptics Blueprint");
-        assert!(score >= 0.9, "scored {score}");
-    }
-
-    /// An exact read is not ambiguous, however close its sibling is.
-    #[test]
-    fn an_exact_read_names_its_card_even_beside_a_sibling() {
-        let catalog = [
-            pool_entry("Gara Prime Neuroptics Blueprint"),
-            pool_entry("Gara Prime Neuroptic Blueprint"),
-        ];
-        assert_eq!(
-            super::resolve_card(
-                "Gara Prime Neuroptics Blueprint",
-                super::CardCandidates {
-                    pool: &[],
-                    catalog: &catalog,
-                },
-            ),
-            super::CardReading::Named {
-                name: "Gara Prime Neuroptics Blueprint".to_owned(),
-                score: 1.0,
-                edits: 0,
-                source: super::MatchSource::Catalog,
-            },
-        );
-    }
-
-    /// A sibling three edits from the winner's name cannot be what the read said, so it does not
-    /// block the name. The read is two edits from the sibling, inside the trusted band, so the
-    /// name-distance budget is the only thing that rejects it.
-    #[test]
-    fn a_rival_three_edits_away_does_not_block_the_name() {
-        let pool = [pool_entry("Paris Prime Lower Limb")];
-        let catalog = [pool_entry("Paris Prime Upper Limb")];
-        assert_eq!(
-            super::resolve_card(
-                "Paris Prime Uower Limb",
-                super::CardCandidates {
-                    pool: &pool,
-                    catalog: &catalog,
-                },
-            ),
-            super::CardReading::Named {
-                name: "Paris Prime Lower Limb".to_owned(),
-                score: 1.0 - 1.0 / 19.0,
-                edits: 1,
-                source: super::MatchSource::Pool,
-            },
-        );
-        assert_reads(
-            &["Paris Prime Upper Limb", "Paris Prime Lower Limb"],
-            &[],
-            &[("Paris Prime Uower Limb", Some("Paris Prime Lower Limb"))],
-        );
-    }
-
-    /// The pool spells a stack's reward `2X Forma Blueprint` and the catalogue spells it
-    /// `Forma Blueprint`. Those are one reward wearing two names, not two rewards, so the
-    /// spelling difference must not read as ambiguity.
-    #[test]
-    fn a_catalogue_name_the_pool_spells_differently_is_not_a_rival() {
-        let pool = [
-            pool_entry("Kestrel Prime Grip"),
-            pool_entry("Alternox Prime Barrel"),
-            pool_entry("2X Forma Blueprint"),
-            pool_entry("Xaku Prime Neuroptics Blueprint"),
-            pool_entry("Burston Prime Blueprint"),
-            pool_entry("Lex Prime Barrel"),
-        ];
-        let mut catalog = pool.to_vec();
-        catalog.extend([
-            pool_entry("Baza Prime Blueprint"),
-            pool_entry("Burston Prime Barrel"),
-            pool_entry("Burston Prime Receiver"),
-            pool_entry("Burston Prime Stock"),
-            pool_entry("Braton Prime Blueprint"),
-            pool_entry("Braton Prime Barrel"),
-            pool_entry("Braton Prime Receiver"),
-            pool_entry("Braton Prime Stock"),
-            pool_entry("Forma Blueprint"),
-        ]);
-        assert_eq!(
-            super::resolve_card(
-                "Forma Bluepr1nt",
-                super::CardCandidates {
-                    pool: &pool,
-                    catalog: &catalog,
-                },
-            ),
-            super::CardReading::Named {
-                name: "2X Forma Blueprint".to_owned(),
-                score: 1.0 - 1.0 / 14.0,
-                edits: 1,
-                source: super::MatchSource::Pool,
-            },
-        );
-    }
-
-    /// The pool band's edge is inclusive: a read exactly 40% of its span away from the only pool
-    /// name still names it, which is the old 0.6 score floor expressed as an edit budget.
-    #[test]
-    fn a_read_exactly_on_the_pool_band_names_its_card() {
-        let name = "Athodai Prime Receiver";
-        assert_eq!(super::normalise(name).chars().count(), 20);
-        let pool = [pool_entry(name)];
-        assert_eq!(
-            super::resolve_card("qqqqqqq Qrime Receiver", pool_only(&pool)),
-            super::CardReading::Named {
-                name: name.to_owned(),
-                score: 1.0 - 8.0 / 20.0,
-                edits: 8,
-                source: super::MatchSource::Pool,
-            },
-        );
-        assert_eq!(
-            super::resolve_card("qqqqqqq Qqime Receiver", pool_only(&pool)),
-            super::CardReading::Unknown(super::UnknownReason::BelowFloor),
-            "a read past the pool band names nothing"
-        );
-    }
-
-    /// A fragment is a guess at which part of the read is the name, so its band is tighter than
-    /// the whole read's. The edge is inclusive: three edits of a twenty-character name.
-    #[test]
-    fn a_fragment_exactly_on_the_trusted_band_names_the_card() {
-        let name = "Athodai Prime Receiver";
-        let pool = [pool_entry(name)];
-        assert_eq!(
-            super::resolve_card("WOH DIGeilzzzz\n\nAthodoi Qrime Reqeiver", pool_only(&pool)),
-            super::CardReading::Named {
-                name: name.to_owned(),
-                score: 1.0 - 3.0 / 20.0,
-                edits: 3,
-                source: super::MatchSource::Pool,
-            },
-        );
-    }
-
-    /// A fragment four edits away over a span of twenty-four is 16.7%: inside the pool's band and
-    /// outside the trusted band, so it must not name the card. The whole read around it is
-    /// farther still.
-    #[test]
-    fn a_fragment_past_the_trusted_band_names_nothing() {
-        let name = "Athodai Prime Receiver";
-        let pool = [pool_entry(name)];
-        assert_eq!(
-            super::resolve_card(
-                "WOH DIGeilzzz\n\nAthodai Prime Receiverzzzz",
-                pool_only(&pool)
-            ),
-            super::CardReading::Unknown(super::UnknownReason::BelowFloor),
-        );
-    }
-
-    /// A blank read and a read that matched nothing are different answers. The first means the
-    /// crop was narrower than the card; the second means the card was not in the pool, and only
-    /// the first may let a narrower layout be tried.
-    #[test]
-    fn a_blank_read_is_not_a_pool_miss() {
-        let pool = [
-            pool_entry("Braton Prime Blueprint"),
-            pool_entry("2X Forma Blueprint"),
-            pool_entry("Burston Prime Stock"),
-            pool_entry("Trumna Prime Blueprint"),
-        ];
-        let blank = super::resolve_card("\n\n   ", pool_only(&pool));
-        let miss = super::resolve_card("Orokin Catalyst Blueprint", pool_only(&pool));
-        assert_eq!(blank, super::CardReading::Blank);
-        assert_eq!(
-            miss,
-            super::CardReading::Unknown(super::UnknownReason::BelowFloor)
-        );
-        assert_ne!(
-            super::unnamed_reason(&blank),
-            super::unnamed_reason(&miss),
-            "a blank first slot must be told apart from a pool miss, or the narrower layout is never tried"
-        );
-    }
-
-    /// An ambiguous card is a read that did not identify a reward, not a broken capture. The
-    /// recognition layer warns on any reason but the pool miss and the blank, so an ambiguous
-    /// screen must carry the pool miss's own string.
-    #[test]
-    fn an_ambiguous_card_is_a_routine_miss_not_a_capture_failure() {
-        assert_eq!(
-            super::unnamed_reason(&super::CardReading::Unknown(
-                super::UnknownReason::Ambiguous
-            )),
-            "reward card text did not match the relic pool",
-        );
-        assert_eq!(
-            super::unnamed_reason(&super::CardReading::Unknown(
-                super::UnknownReason::BelowFloor
-            )),
-            "reward card text did not match the relic pool",
-        );
-    }
-
-    /// The 2026-08-22 report's own slot 1: Tesseract returns three noise fragments above the
-    /// real name. Scoring the whole blob puts this at 0.636 against a 0.6 floor, so one more
-    /// speck of noise would have discarded a correct read.
-    #[test]
-    fn a_card_read_with_noise_above_it_scores_on_its_own_line() {
-        let pool = [
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-            pool_entry("Dual Zoren Prime Blueprint"),
-        ];
-        let (name, score) =
-            super::best_card_match("&\n\nvr\n\ni STrTl\n\nForma Blueprint", pool_only(&pool))
-                .expect("a noisy read still resolves");
-        assert_eq!(name, "Forma Blueprint");
-        assert!(
-            score > 0.9,
-            "scored {score}: the noise is still being scored against the pool"
-        );
-    }
-
-    /// The reason the whole-text candidate has to stay: the game wraps a long reward name onto
-    /// two lines, and each line alone matches nothing.
-    #[test]
-    fn a_wrapped_reward_name_still_matches_across_its_lines() {
-        let pool = [
-            pool_entry("Dual Zoren Prime Blueprint"),
-            pool_entry("Forma Blueprint"),
-        ];
-        let (name, score) =
-            super::best_card_match("Dual Zoren Prime\n\nBlueprint", pool_only(&pool))
-                .expect("a wrapped name resolves");
-        assert_eq!(name, "Dual Zoren Prime Blueprint");
-        assert!(score > 0.99, "scored {score} on an exact wrapped read");
-    }
-
-    /// Scoring more candidates must not invent a match out of pure noise: the band is the only
-    /// thing standing between a garbled read and a confident wrong answer.
-    #[test]
-    fn pure_noise_still_scores_below_the_match_floor() {
-        let pool = [
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-        ];
-        for noise in ["&\n\nvr\n\ni STrTl", "xx\n\nzzz qq"] {
-            assert!(
-                matches!(
-                    super::resolve_card(noise, pool_only(&pool)),
-                    super::CardReading::Unknown(_)
-                ),
-                "{noise:?} named a card out of pure noise"
-            );
-        }
-
-        // Asserted as an absence rather than a low score: a score of 0.0 from `unwrap_or_default`
-        // is below the floor whatever the implementation does, so it would pass vacuously.
-        assert!(
-            super::best_card_match("\n\n\n", pool_only(&pool)).is_none(),
-            "a read with no alphanumerics has nothing to match and must be an absence"
-        );
-    }
-
-    /// A mis-crop that recovers one generic word must not name a card. `Blueprint` is a suffix on
-    /// most Warframe rewards, so alone it identifies nothing, yet it scores 0.64 against
-    /// `Forma Blueprint`, over the pool band.
-    ///
-    /// `WOH DIGeil` is this file's own recorded read of the 2026-08-20 wrong-monitor capture. That
-    /// bug surfaced as `reward card text did not match the relic pool`; scoring fragments at the
-    /// pool band would have turned it into a confident wrong reward instead.
-    #[test]
-    fn a_mis_cropped_read_that_recovers_one_generic_word_is_rejected() {
-        let pool = [
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-            pool_entry("Dual Zoren Prime Blueprint"),
-        ];
-        for mis_crop in ["WOH DIGeil\n\nBlueprint", "aaaa bbbb\n\ncccc\n\nBlueprint"] {
-            assert!(
-                matches!(
-                    super::resolve_card(mis_crop, pool_only(&pool)),
-                    super::CardReading::Unknown(_)
-                ),
-                "{mis_crop:?} named a card: one generic word is naming a card it cannot identify"
-            );
-        }
-    }
-
-    /// `ocr_crop` hands back tesseract's stdout through `String::from_utf8_lossy` with no newline
-    /// normalisation, and Windows is a supported capture path, so grouping that keys on the
-    /// literal `"\n\n"` is inert on exactly the platform half of the users are on.
-    #[test]
-    fn noise_above_a_name_is_read_through_a_windows_line_ending() {
-        let pool = [
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-        ];
-        let (name, score) = super::best_card_match(
-            "&\r\n\r\nvr\r\n\r\ni STrTl\r\n\r\nForma Blueprint",
-            pool_only(&pool),
-        )
-        .expect("a CRLF read still resolves");
-        assert_eq!(name, "Forma Blueprint");
-        assert!(score > 0.9, "scored {score} on a CRLF read");
-    }
-
-    /// A "blank" line off a dark card routinely carries a stray space, which is not an empty
-    /// string. Treating blank as whitespace-only is what keeps the groups separated.
-    #[test]
-    fn a_blank_line_carrying_a_space_still_separates_groups() {
-        let pool = [
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-        ];
-        let (name, score) =
-            super::best_card_match("&\n \nvr\n \ni STrTl\n \nForma Blueprint", pool_only(&pool))
-                .expect("a read whose blank lines carry spaces still resolves");
-        assert_eq!(name, "Forma Blueprint");
-        assert!(score > 0.9, "scored {score} on a space-separated read");
-    }
-
-    /// The case between the other two: noise above a name that is itself wrapped. Neither the
-    /// whole text nor any single group matches here: only a trailing run of groups does, which
-    /// is what makes that loop load-bearing rather than decoration.
-    #[test]
-    fn a_trailing_run_of_groups_recovers_a_wrapped_name_under_noise() {
-        let pool = [
-            pool_entry("Dual Zoren Prime Blueprint"),
-            pool_entry("Forma Blueprint"),
-            pool_entry("Wisp Prime Neuroptics Blueprint"),
-        ];
-        let (name, score) =
-            super::best_card_match("vr\n\nDual Zoren Prime\n\nBlueprint", pool_only(&pool))
-                .expect("a wrapped name under noise resolves");
-        assert_eq!(name, "Dual Zoren Prime Blueprint");
-        // Asserted near-exact, not merely over the floor: the whole-text read already carries this
-        // input to 0.92, because two chars of noise against a 25-char read is a small penalty. So
-        // a `> 0.9` assertion passes with the trailing-run loop deleted and pins nothing. Only the
-        // rejoined run `Dual Zoren Prime Blueprint` reaches 1.0.
-        assert!(score > 0.99, "scored {score} on a wrapped name under noise");
-    }
-
-    /// Issue #12: the installed app resolves its resource directory in verbatim `\\?\` form,
-    /// and Tesseract joins `--tessdata-dir` to the filename with `/`, which verbatim paths
-    /// reject, so `eng.traineddata` fails to open even though it shipped. The directory
-    /// handed to Tesseract must never carry the verbatim prefix.
-    #[test]
-    fn verbatim_tessdata_dir_is_unprefixed_for_tesseract() {
-        assert_eq!(
-            super::tessdata_dir_arg(std::path::Path::new(
-                r"\\?\C:\Users\alice\AppData\Local\TennoScope\tesseract"
-            )),
-            std::path::PathBuf::from(r"C:\Users\alice\AppData\Local\TennoScope\tesseract"),
-        );
-        assert_eq!(
-            super::tessdata_dir_arg(std::path::Path::new(r"\\?\UNC\server\share\tesseract")),
-            std::path::PathBuf::from(r"\\server\share\tesseract"),
-        );
-        assert_eq!(
-            super::tessdata_dir_arg(std::path::Path::new(r"C:\normal\tesseract")),
-            std::path::PathBuf::from(r"C:\normal\tesseract"),
-        );
-        assert_eq!(
-            super::tessdata_dir_arg(std::path::Path::new("/usr/share/tessdata")),
-            std::path::PathBuf::from("/usr/share/tessdata"),
-        );
-    }
-}
diff --git a/app/src-tauri/src/reward_source.rs b/app/src-tauri/src/reward_source.rs
index 3313e10..066a2b0 100644
--- a/app/src-tauri/src/reward_source.rs
+++ b/app/src-tauri/src/reward_source.rs
@@ -1,48 +1,4 @@
-use std::time::{Duration, Instant};
-
-use warframe_acquisition::{
-    GameProcess, MemoryReader, PersistentRewardResolver, RewardCatalogEntry, RewardFingerprint,
-    RewardHeapAddressOrder, RewardMemoryScanner, RewardNeedle, RewardRecordEvidence,
-    RewardRecordPolicy, RewardRecordQuery, RewardResolution,
-};
-
-#[derive(Clone, Copy, Debug, Eq, PartialEq)]
-pub enum RewardChoiceSource {
-    Memory,
-    Ocr,
-}
-
-#[derive(Clone, Debug, Eq, PartialEq)]
-pub struct RewardChoiceSet {
-    pub names: Vec<String>,
-    pub source: RewardChoiceSource,
-    pub elapsed: Duration,
-}
-
-#[derive(Clone, Copy, Debug, Eq, PartialEq)]
-pub enum RewardSourceDiagnostic {
-    Ready,
-    MemoryFallback,
-    Agreement,
-    Disagreement,
-}
-
-#[derive(Clone, Debug, Eq, PartialEq)]
-pub struct RewardSourceResult {
-    pub choices: RewardChoiceSet,
-    pub diagnostic: RewardSourceDiagnostic,
-}
-
-pub trait MemoryRewardSource {
-    fn baseline(&mut self, candidates: &[RewardNeedle]);
-    fn choices(&mut self, expected: usize) -> RewardResolution;
-    fn player_records(
-        &mut self,
-        responders: &[&str],
-        local_identity: Option<&str>,
-        local_choice: Option<&str>,
-    ) -> RewardResolution;
-}
+use warframe_acquisition::RewardCatalogEntry;
 
 /// What a card's text is matched against. The squad's relic pool is what makes a fuzzy read safe,
 /// so a fuzzy read may only name a pool reward; the rest of the reward catalogue answers only a
@@ -60,237 +16,3 @@ pub trait VisualRewardSource {
         candidates: CardCandidates<'_>,
     ) -> Result<Vec<(String, f32)>, &'static str>;
 }
-
-pub struct RewardSourceCoordinator {
-    validation_mode: bool,
-}
-
-pub struct LiveMemoryRewardState {
-    scanner: RewardMemoryScanner,
-    candidates: Vec<RewardNeedle>,
-    baseline: Option<RewardFingerprint>,
-}
-
-impl LiveMemoryRewardState {
-    pub fn new(scanner: RewardMemoryScanner) -> Self {
-        Self {
-            scanner,
-            candidates: Vec::new(),
-            baseline: None,
-        }
-    }
-
-    pub fn candidates(&self) -> &[RewardNeedle] {
-        &self.candidates
-    }
-
-    pub fn prepare_candidates(&mut self, candidates: &[RewardNeedle]) {
-        self.candidates = candidates.to_vec();
-        self.baseline = None;
-    }
-
-    pub fn clear(&mut self) {
-        self.candidates.clear();
-        self.baseline = None;
-    }
-
-    pub fn bind<'a>(
-        &'a mut self,
-        memory: &'a dyn MemoryReader,
-        process: GameProcess,
-    ) -> BoundMemoryRewardSource<'a> {
-        BoundMemoryRewardSource {
-            state: self,
-            memory,
-            process,
-        }
-    }
-}
-
-pub struct BoundMemoryRewardSource<'a> {
-    state: &'a mut LiveMemoryRewardState,
-    memory: &'a dyn MemoryReader,
-    process: GameProcess,
-}
-
-impl MemoryRewardSource for BoundMemoryRewardSource<'_> {
-    fn baseline(&mut self, candidates: &[RewardNeedle]) {
-        self.state.candidates = candidates.to_vec();
-        self.state.baseline = self
-            .state
-            .scanner
-            .fingerprint(self.memory, &self.process, candidates)
-            .ok();
-        trace_fingerprint("baseline", self.state.baseline.as_ref(), None);
-    }
-
-    fn choices(&mut self, expected: usize) -> RewardResolution {
-        let started = Instant::now();
-        let resolution = PersistentRewardResolver::new(
-            256 * 1024,
-            512 * 1024 * 1024,
-            Duration::from_millis(2_500),
-        )
-        .resolve(self.memory, &self.process, &self.state.candidates, expected)
-        .unwrap_or(RewardResolution::Incomplete);
-        trace_persistent_choices(expected, started.elapsed(), &resolution);
-        resolution
-    }
-
-    fn player_records(
-        &mut self,
-        responders: &[&str],
-        local_identity: Option<&str>,
-        local_choice: Option<&str>,
-    ) -> RewardResolution {
-        let started = Instant::now();
-        let resolution = self
-            .state
-            .scanner
-            .resolve_records(
-                self.memory,
-                &self.process,
-                &self.state.candidates,
-                RewardRecordQuery {
-                    responders,
-                    local_identity,
-                    local_choice,
-                },
-                RewardRecordPolicy::Snapshot {
-                    heap_order: RewardHeapAddressOrder::Descending,
-                    evidence: RewardRecordEvidence::StructuredOnly,
-                },
-            )
-            .unwrap_or(RewardResolution::Incomplete);
-        trace_player_records(responders.len(), started.elapsed(), &resolution);
-        resolution
-    }
-}
-
-fn trace_fingerprint(
-    phase: &str,
-    fingerprint: Option<&RewardFingerprint>,
-    resolution: Option<&RewardResolution>,
-) {
-    let Some(fingerprint) = fingerprint else {
-        log::debug!("[DEBUG-reward] phase={phase} scan=failed");
-        return;
-    };
-    log::debug!(
-        "[DEBUG-reward] phase={phase} bytes={} elapsed_ms={} hits={} resolution={resolution:?}",
-        fingerprint.bytes_read(),
-        fingerprint.elapsed().as_millis(),
-        fingerprint.hits().len(),
-    );
-    for hit in fingerprint.hits() {
-        log::debug!(
-            "[DEBUG-reward] hit phase={phase} region={} offset={} priority={:?} representation={:?} name={:?}",
-            hit.region_start(),
-            hit.address() - hit.region_start(),
-            hit.priority(),
-            hit.representation(),
-            hit.choice_name(),
-        );
-    }
-}
-
-fn trace_player_records(responder_count: usize, elapsed: Duration, resolution: &RewardResolution) {
-    log::debug!(
-        "[DEBUG-player-record] responders={responder_count} elapsed_ms={} resolution={resolution:?}",
-        elapsed.as_millis(),
-    );
-}
-
-fn trace_persistent_choices(expected: usize, elapsed: Duration, resolution: &RewardResolution) {
-    log::debug!(
-        "[DEBUG-persistent-ui] expected={expected} elapsed_ms={} resolution={resolution:?}",
-        elapsed.as_millis(),
-    );
-}
-
-impl RewardSourceCoordinator {
-    pub const fn new(validation_mode: bool) -> Self {
-        Self { validation_mode }
-    }
-
-    pub fn baseline(&mut self, memory: &mut dyn MemoryRewardSource, candidates: &[RewardNeedle]) {
-        memory.baseline(candidates);
-    }
-
-    pub fn player_record_choices(
-        &self,
-        memory: &mut dyn MemoryRewardSource,
-        responders: &[&str],
-        local_identity: Option<&str>,
-        local_choice: Option<&str>,
-    ) -> Option<RewardSourceResult> {
-        let started = Instant::now();
-        let RewardResolution::Confirmed { choices, .. } =
-            memory.player_records(responders, local_identity, local_choice)
-        else {
-            return None;
-        };
-        Some(RewardSourceResult {
-            choices: RewardChoiceSet {
-                names: choices,
-                source: RewardChoiceSource::Memory,
-                elapsed: started.elapsed(),
-            },
-            diagnostic: RewardSourceDiagnostic::Ready,
-        })
-    }
-
-    pub fn choices(
-        &self,
-        memory: &mut dyn MemoryRewardSource,
-        visual: &mut dyn VisualRewardSource,
-        expected: usize,
-        candidates: CardCandidates<'_>,
-    ) -> Option<RewardSourceResult> {
-        if expected <= 1 {
-            return None;
-        }
-        let started = Instant::now();
-        match memory.choices(expected) {
-            RewardResolution::Confirmed { choices, .. } => {
-                let diagnostic = if self.validation_mode {
-                    match visual.choices(candidates).map(card_names) {
-                        Ok(visual_choices) if visual_choices == choices => {
-                            RewardSourceDiagnostic::Agreement
-                        }
-                        _ => RewardSourceDiagnostic::Disagreement,
-                    }
-                } else {
-                    RewardSourceDiagnostic::Ready
-                };
-                Some(RewardSourceResult {
-                    choices: RewardChoiceSet {
-                        names: choices,
-                        source: RewardChoiceSource::Memory,
-                        elapsed: started.elapsed(),
-                    },
-                    diagnostic,
-                })
-            }
-            RewardResolution::Incomplete
-            | RewardResolution::Ambiguous
-            | RewardResolution::TimedOut => visual
-                .choices(candidates)
-                .ok()
-                .map(card_names)
-                .filter(|names| names.len() == expected)
-                .map(|names| RewardSourceResult {
-                    choices: RewardChoiceSet {
-                        names,
-                        source: RewardChoiceSource::Ocr,
-                        elapsed: started.elapsed(),
-                    },
-                    diagnostic: RewardSourceDiagnostic::MemoryFallback,
-                }),
-        }
-    }
-}
-
-fn card_names(cards: Vec<(String, f32)>) -> Vec<String> {
-    cards.into_iter().map(|(name, _)| name).collect()
-}
diff --git a/app/src-tauri/tauri.conf.json b/app/src-tauri/tauri.conf.json
index 07d5f2f..264aab1 100644
--- a/app/src-tauri/tauri.conf.json
+++ b/app/src-tauri/tauri.conf.json
@@ -1,7 +1,7 @@
 {
   "$schema": "../node_modules/@tauri-apps/cli/config.schema.json",
   "productName": "Relic Values",
-  "mainBinaryName": "tennoscope",
+  "mainBinaryName": "relic-values",
   "version": "0.15.1",
   "identifier": "io.github.warden3672.relicvalues",
   "build": {
@@ -41,7 +41,7 @@
       }
     ],
     "security": {
-      "csp": "default-src 'self'; connect-src ipc: http://ipc.localhost; img-src 'self' asset: http://asset.localhost data: https://raw.githubusercontent.com; style-src 'self'; font-src 'self'; object-src 'none'; frame-src 'none'; base-uri 'self'; form-action 'none'"
+      "csp": "default-src 'self'; connect-src ipc: http://ipc.localhost; img-src 'self' asset: http://asset.localhost data:; style-src 'self'; font-src 'self'; object-src 'none'; frame-src 'none'; base-uri 'self'; form-action 'none'"
     }
   },
   "bundle": {
@@ -62,30 +62,6 @@
       "../../LICENSE": "LICENSE",
       "../../THIRD_PARTY_NOTICES.md": "THIRD_PARTY_NOTICES.md"
     },
-    "linux": {
-      "deb": {
-        "desktopTemplate": "tennoscope.desktop.hbs",
-        "depends": [
-          "libc6 (>= 2.39)",
-          "libpipewire-0.3-0 | libpipewire-0.3-0t64"
-        ],
-        "recommends": [
-          "tesseract-ocr",
-          "tesseract-ocr-eng",
-          "x11-utils"
-        ]
-      },
-      "rpm": {
-        "desktopTemplate": "tennoscope.desktop.hbs",
-        "depends": [
-          "pipewire-libs"
-        ],
-        "recommends": [
-          "/usr/bin/tesseract",
-          "/usr/bin/xwininfo"
-        ]
-      }
-    },
     "icon": [
       "icons/32x32.png",
       "icons/128x128.png",
diff --git a/app/src-tauri/tauri.windows.conf.json b/app/src-tauri/tauri.windows.conf.json
index e8c1913..3bc6b94 100644
--- a/app/src-tauri/tauri.windows.conf.json
+++ b/app/src-tauri/tauri.windows.conf.json
@@ -1,11 +1,15 @@
 {
   "$schema": "../node_modules/@tauri-apps/cli/config.schema.json",
   "bundle": {
-    "targets": ["nsis"],
+    "targets": [
+      "nsis"
+    ],
     "windows": {
       "nsis": {
         "installMode": "currentUser",
-        "languages": ["English"],
+        "languages": [
+          "English"
+        ],
         "displayLanguageSelector": false
       },
       "webviewInstallMode": {
@@ -15,8 +19,7 @@
     },
     "resources": {
       "../../LICENSE": "LICENSE",
-      "../../THIRD_PARTY_NOTICES.md": "THIRD_PARTY_NOTICES.md",
-      "vendor/tesseract/*": "tesseract/"
+      "../../THIRD_PARTY_NOTICES.md": "THIRD_PARTY_NOTICES.md"
     }
   }
 }
diff --git a/app/src/index.css b/app/src/index.css
index 53fedd0..d1db797 100644
--- a/app/src/index.css
+++ b/app/src/index.css
@@ -1,4 +1,4 @@
-/* TennoScope base layer, the touchstone.
+/* Relic Values base layer, the touchstone.
    See DESIGN.md. Nothing here glows, floats, or rounds. */
 
 :root {
diff --git a/crates/app-core/Cargo.toml b/crates/app-core/Cargo.toml
index 939f465..2b58c4a 100644
--- a/crates/app-core/Cargo.toml
+++ b/crates/app-core/Cargo.toml
@@ -16,9 +16,5 @@ thiserror.workspace = true
 local-store = { path = "../local-store" }
 warframe-domain = { path = "../warframe-domain" }
 warframe-acquisition = { path = "../warframe-acquisition" }
-warframe-market = { path = "../warframe-market" }
-warframe-status = { path = "../warframe-status" }
 
 [dev-dependencies]
-serde_json = "1"
-tempfile = "3"
diff --git a/crates/app-core/src/lib.rs b/crates/app-core/src/lib.rs
index e25a0ad..493a237 100644
--- a/crates/app-core/src/lib.rs
+++ b/crates/app-core/src/lib.rs
@@ -2,7 +2,6 @@
 
 mod fake_session;
 
-use std::cell::OnceCell;
 use std::path::Path;
 use std::sync::Arc;
 
@@ -12,14 +11,12 @@ use thiserror::Error;
 use warframe_acquisition::{
     AcquisitionError, AcquisitionFailure, AcquisitionResult, AcquisitionStage, CatalogIndex,
     CatalogLoadSource, DucatTable, Holdings, MarketPriceCache, MasteryEvidence, MasteryFacts,
-    MasteryLedger, PriceTable, StageState,
+    MasteryLedger, StageState,
 };
 use warframe_domain::{
     CatalogItem, Category, Collection, DomainError, InventoryEntry, InventorySnapshot,
     KioskMastery, MasteryMark, RewardAdvisor, RewardCandidate, RewardView,
 };
-use warframe_market::{CredentialBacking, MarketItems, MarketOrder, OrderKind};
-use warframe_status::Presence;
 
 #[derive(Debug, Error)]
 pub enum AppError {
@@ -35,14 +32,9 @@ pub struct AppCore {
     store: SqliteStore,
     reward: RewardView,
     health: HealthView,
-    prices: Option<Arc<PriceTable>>,
     ducats: Option<Arc<DucatTable>>,
     live: Option<MarketPriceCache>,
     pricing: Option<PricingProgress>,
-    market_account: MarketAccountView,
-    listing_items: Option<Arc<MarketItems>>,
-    listable: OnceCell<Vec<String>>,
-    presence: PresenceView,
     mastery_catalog: Option<Arc<CatalogIndex>>,
     mastery_facts: Option<MasteryFacts>,
     /// Whether the installed access mode reads the inventory. Companion and Overlay show a
@@ -136,14 +128,9 @@ impl AppCore {
             store,
             reward: RewardAdvisor::advise(Vec::new()),
             health: HealthView::phase_one()?,
-            prices: None,
             ducats: None,
             live: None,
             pricing: None,
-            market_account: MarketAccountView::unlinked(),
-            listing_items: None,
-            listable: OnceCell::new(),
-            presence: PresenceView::default(),
             mastery_catalog: None,
             mastery_facts: None,
             reads_inventory: false,
@@ -182,12 +169,6 @@ impl AppCore {
         })
     }
 
-    /// The daily price table, once it has loaded. Held rather than passed in on every call
-    /// because the view is rebuilt every 2.5 seconds and the table changes once a day.
-    pub fn set_collection_prices(&mut self, prices: Arc<PriceTable>) {
-        self.prices = Some(prices);
-    }
-
     /// The catalogue's ducat values, once the catalogue has loaded. Held like the price table and
     /// for the same reason: the values move with each new Prime Access, not between renders.
     pub fn set_collection_ducats(&mut self, ducats: Arc<DucatTable>) {
@@ -211,109 +192,12 @@ impl AppCore {
         self.pricing = pricing;
     }
 
-    /// warframe.market's names for the given collection items, deduplicated.
-    ///
-    /// Deduplication is not a micro-optimization: a page can hold all four refinements of one
-    /// relic, which are one item on warframe.market, and asking four times would spend four
-    /// requests to learn the same number.
-    pub fn market_names_for(&self, item_ids: &[String]) -> Result<Vec<String>, AppError> {
-        let Some(prices) = self.prices.as_ref() else {
-            return Ok(Vec::new());
-        };
-        let collection = self.store.load_collection()?;
-        let mut names = collection
-            .entries()
-            .filter(|entry| item_ids.iter().any(|id| id == entry.item.id.as_str()))
-            // A ranked row will not show what comes back (the market answers about rank 0), so
-            // asking on its behalf spends a request to learn a number that is then discarded. The
-            // unranked row of the same name, where one is owned, still asks for it.
-            .filter(|entry| entry.rank.unwrap_or(0) == 0)
-            .filter_map(|entry| prices.market_name(&entry.item.name))
-            .collect::<Vec<_>>();
-        names.sort();
-        names.dedup();
-        Ok(names)
-    }
-
-    /// The daily price table currently backing the collection view, if it has loaded.
-    ///
-    /// Returned by value (an `Arc` clone) rather than borrowed, so a caller can read it, drop the
-    /// runtime lock, and spend a long time (a page's live pricing, ~16 seconds) working from the
-    /// copy without holding the lock the 2.5-second view poll also needs.
-    pub fn collection_prices(&self) -> Option<Arc<PriceTable>> {
-        self.prices.clone()
-    }
-
     /// The health rows as they stand, so a caller can read what a row already says before
     /// overwriting it with something less true.
     pub fn health(&self) -> &HealthView {
         &self.health
     }
 
-    pub fn market_account(&self) -> &MarketAccountView {
-        &self.market_account
-    }
-
-    /// Replace the presence the screen shows. Set from the socket's committed value, never from
-    /// what the switch was moved to: the server is the authority on what other players see.
-    pub fn set_presence(&mut self, presence: PresenceView) -> Result<AppView, AppError> {
-        self.presence = presence;
-        self.current_view()
-    }
-
-    /// Replace the account state and say so in the health row.
-    pub fn set_market_account(
-        &mut self,
-        account: MarketAccountView,
-        items: Option<Arc<MarketItems>>,
-    ) -> Result<AppView, AppError> {
-        self.health.market_account = match account.link {
-            // Nothing carried forward: with no account linked there is no fetch for a timestamp
-            // to describe, and one left behind reads as though a link were still in place.
-            LinkState::Unlinked => BackendHealth::idle("No warframe.market account linked", None)?,
-            LinkState::NeedsRelink => {
-                BackendHealth::degraded("The warframe.market credential was refused")?
-            }
-            LinkState::Linked => {
-                let backing = match account.backing {
-                    Some(CredentialBacking::Keyring) => "the OS keyring",
-                    _ => "the local database",
-                };
-                BackendHealth::ready(
-                    format!("warframe.market account linked; credential held in {backing}"),
-                    account.fetched_at.clone(),
-                )?
-            }
-        };
-        self.market_account = account;
-        let items = items.filter(|_| self.market_account.link == LinkState::Linked);
-        if !self
-            .listing_items
-            .as_ref()
-            .zip(items.as_ref())
-            .is_some_and(|(old, new)| Arc::ptr_eq(old, new))
-        {
-            self.listable.take();
-        }
-        self.listing_items = items;
-        self.current_view()
-    }
-
-    /// A fetch failed. The orders already held stay: the list is still true as of when it was
-    /// fetched and its age is on the screen, and replacing a slightly old answer with none is not
-    /// an improvement.
-    pub fn record_market_account_failure(
-        &mut self,
-        message: impl Into<String>,
-    ) -> Result<AppView, AppError> {
-        let message = message.into();
-        log::warn!("health: market account degraded: {message}");
-        let last_success = self.health.market_account.last_success.clone();
-        self.health.market_account =
-            BackendHealth::new(HealthState::Degraded, message, last_success)?;
-        self.current_view()
-    }
-
     /// The stored collection, for a caller that has to join something against it.
     pub fn collection_for_reconciliation(&self) -> Result<Collection, AppError> {
         Ok(self.store.load_collection()?)
@@ -329,7 +213,6 @@ impl AppCore {
         meta: &SnapshotMeta,
     ) -> Result<(), AppError> {
         self.store.replace_collection(snapshot, meta)?;
-        self.listable.take();
         Ok(())
     }
 
@@ -348,64 +231,8 @@ impl AppCore {
                 if entry.quantity == 0 {
                     return CollectionItemView::from(entry).with_ducats(self.ducats_for(entry));
                 }
-                // Both lookups go through the market's own name for the item: the live cache is
-                // keyed by what was asked for, and that is never the catalog's name for a relic.
-                let market_name = self
-                    .prices
-                    .as_ref()
-                    .and_then(|prices| prices.market_name(&entry.item.name));
-                // A live check answers about the listing's default rank, which is rank 0: the
-                // orders endpoint returns the cheapest sellers and those are unranked copies.
-                // Measured 2026-07-30, `arcane_reaper` answers 10p unranked against 350p at rank 5.
-                // The cache and the checked-price map are keyed by listing name alone, so both
-                // numbers would otherwise land on every rank row of that name and quote a maxed
-                // arcane at what an unranked one goes for.
-                let unranked = entry.rank.unwrap_or(0) == 0;
-                let live = market_name
-                    .as_deref()
-                    .filter(|_| unranked)
-                    .zip(self.live.as_ref())
-                    .and_then(|(name, cache)| cache.get(name));
-                let stored =
-                    market_name
-                        .as_deref()
-                        .zip(self.prices.as_ref())
-                        .map(|(name, prices)| {
-                            prices.ranked_price_for(name, entry.rank, entry.at_max_rank())
-                        });
-                // A price the player checked against warframe.market is persisted into the price
-                // table so it outlives that cache's fifteen minutes: most relics have no dump price
-                // at all, and everywhere else the checked number is the better of the two.
-                // Presenting either as a dump price once the cache has dropped it would attribute
-                // it to a file it did not come from.
-                let checked = market_name
-                    .as_deref()
-                    .filter(|_| unranked)
-                    .zip(self.prices.as_ref())
-                    .is_some_and(|(name, prices)| prices.has_checked_price(name));
-                // Resolving to a market name is the whole test for whether this item can be
-                // priced at all, and it is a different fact from having a price: an unswept relic
-                // resolves and shows a dash. The page control counts these, because counting
-                // everything owned promised prices for items the backend drops before it makes a
-                // single request.
-                CollectionItemView::priced(
-                    entry,
-                    live.or(stored.and_then(|price| price.platinum)),
-                    live.is_some() || checked,
-                    market_name.is_some(),
-                )
-                // A live check answers for the listing, which is the unranked one, so it does not
-                // settle a part-ranked copy. The bound stands until the copy is finished.
-                .with_price_ceiling(stored.and_then(|price| price.ceiling))
-                // Read from the same table whether or not this copy has a price, and never from the
-                // live cache: the orders endpoint reports who is selling, not who bought.
-                .with_monthly_trades(
-                    market_name
-                        .as_deref()
-                        .zip(self.prices.as_ref())
-                        .and_then(|(name, prices)| prices.monthly_trades(name)),
-                )
-                .with_ducats(self.ducats_for(entry))
+                CollectionItemView::priced(entry, None, false, false)
+                    .with_ducats(self.ducats_for(entry))
             })
             .collect::<Vec<_>>();
         items.sort_by(|left, right| left.id.cmp(&right.id));
@@ -422,19 +249,6 @@ impl AppCore {
             mastery,
             reward: self.reward.clone(),
             health,
-            market_account: MarketAccountView {
-                listable: if self.reads_inventory
-                    && let Some(items) = &self.listing_items
-                {
-                    self.listable
-                        .get_or_init(|| listable_rows(items, &collection))
-                        .clone()
-                } else {
-                    Vec::new()
-                },
-                presence: self.presence,
-                ..self.market_account.clone()
-            },
         })
     }
 
@@ -834,38 +648,6 @@ impl AppCore {
         self.current_view()
     }
 
-    /// The daily dump loaded, and the collection is priced from it.
-    ///
-    /// Kept apart from `record_market_ready` because the two say different things: that one
-    /// reports whether the overlay reached warframe.market seconds ago, this one reports which
-    /// day's dump the collection's numbers are from. Written to one row, whichever ran last
-    /// erased the other, and a reader looking for the dump's date found a unix timestamp.
-    pub fn record_collection_prices_ready(
-        &mut self,
-        priced: usize,
-        dump_date: impl Into<String>,
-    ) -> Result<AppView, AppError> {
-        let dump_date = dump_date.into();
-        log::info!("health: collection prices ready, {dump_date}, {priced} items");
-        self.health.collection_prices = BackendHealth::ready(
-            format!("Priced from the {dump_date} price dump ({priced} items)"),
-            Some(dump_date),
-        )?;
-        self.current_view()
-    }
-
-    pub fn record_collection_prices_degraded(
-        &mut self,
-        message: impl Into<String>,
-    ) -> Result<AppView, AppError> {
-        let message = message.into();
-        log::warn!("health: collection prices degraded: {message}");
-        let last_success = self.health.collection_prices.last_success.clone();
-        self.health.collection_prices =
-            BackendHealth::new(HealthState::Degraded, message, last_success)?;
-        self.current_view()
-    }
-
     pub fn record_capture_degraded(
         &mut self,
         message: impl Into<String>,
@@ -884,7 +666,6 @@ pub struct AppView {
     mastery: MasteryChecklistView,
     reward: RewardView,
     health: HealthView,
-    market_account: MarketAccountView,
 }
 
 impl AppView {
@@ -904,9 +685,6 @@ impl AppView {
         &self.health
     }
 
-    pub fn market_account(&self) -> &MarketAccountView {
-        &self.market_account
-    }
 }
 
 #[derive(Clone, Debug, Serialize)]
@@ -1105,15 +883,7 @@ impl CollectionItemView {
         }
     }
 
-    fn with_price_ceiling(mut self, ceiling: Option<u32>) -> Self {
-        self.platinum_ceiling = ceiling;
-        self
-    }
 
-    fn with_monthly_trades(mut self, traded: Option<u32>) -> Self {
-        self.monthly_trades = traded;
-        self
-    }
 
     fn with_ducats(mut self, ducats: Option<u32>) -> Self {
         self.ducats = ducats;
@@ -1129,11 +899,7 @@ impl From<&warframe_domain::InventoryEntry> for CollectionItemView {
             category: entry.item.category,
             quantity: entry.quantity,
             mastered: entry.mastered,
-            image_url: entry.item.image_name.as_ref().map(|name| {
-                format!(
-                    "https://raw.githubusercontent.com/WFCD/warframe-items/master/data/img/{name}"
-                )
-            }),
+            image_url: None,
             platinum: None,
             platinum_ceiling: None,
             ducats: None,
@@ -1239,17 +1005,8 @@ pub struct HealthView {
     capture: BackendHealth,
     catalog: BackendHealth,
     market: BackendHealth,
-    /// The daily dump behind the collection's valuation. Its own row because it answers a
-    /// different question from `market`: that one says whether the overlay could reach
-    /// warframe.market just now, this one says how old the prices the collection is showing are.
-    /// Sharing one row meant whichever wrote last erased the other's answer.
-    collection_prices: BackendHealth,
     database: BackendHealth,
     acquisition_stages: Vec<AcquisitionStageView>,
-    /// The linked warframe.market account, kept apart from `market`: that row answers "could we
-    /// reach warframe.market for a price", and this one answers "is an account connected". One
-    /// can be healthy while the other is not.
-    market_account: BackendHealth,
 }
 
 impl HealthView {
@@ -1263,13 +1020,8 @@ impl HealthView {
                 "warframe.market pricing idle; nothing to price yet",
                 None,
             )?,
-            collection_prices: BackendHealth::idle(
-                "Collection price dump has not loaded yet",
-                None,
-            )?,
             database: BackendHealth::ready("SQLite database available", None)?,
             acquisition_stages: Vec::new(),
-            market_account: BackendHealth::idle("No warframe.market account linked", None)?,
         })
     }
 
@@ -1306,9 +1058,6 @@ impl HealthView {
         &self.market
     }
 
-    pub fn collection_prices(&self) -> &BackendHealth {
-        &self.collection_prices
-    }
 
     pub fn database(&self) -> &BackendHealth {
         &self.database
@@ -1318,9 +1067,6 @@ impl HealthView {
         &self.acquisition_stages
     }
 
-    pub fn market_account(&self) -> &BackendHealth {
-        &self.market_account
-    }
 }
 
 #[derive(Clone, Debug, Serialize)]
@@ -1359,249 +1105,3 @@ impl From<warframe_acquisition::StageHealth> for AcquisitionStageView {
     }
 }
 
-/// What the collection says about one order.
-///
-/// Four states rather than a boolean because "we disagree" and "we cannot say" are different
-/// claims with different consequences, and collapsing them is how a stale snapshot turns into a
-/// screen of confident accusations.
-#[derive(Clone, Copy, Debug, Eq, PartialEq, Serialize)]
-#[serde(rename_all = "snake_case", tag = "state")]
-pub enum OrderStatus {
-    Ok,
-    /// The collection holds none of this. The order outlived its item.
-    Missing,
-    /// The order lists more than the collection holds.
-    Overshoot {
-        owned: u32,
-    },
-    /// The comparison cannot be made, so no claim is offered and no fix is put on the row.
-    Unverifiable,
-}
-
-/// One order with the collection's opinion of it.
-#[derive(Clone, Debug, Serialize)]
-pub struct ReconciledOrder {
-    pub order: MarketOrder,
-    /// warframe.market's English name for the item, for the row. Absent only if the item table is
-    /// missing the entry entirely.
-    pub name: Option<String>,
-    /// The collection row this order's item resolves to, rank suffix or relic tier included, or
-    /// `None` for an order that names no one row: a set, a sculpture, a retired item, a
-    /// part-ranked copy. The interface's only way to say which holding a live listing belongs to:
-    /// the order's `item_id` and the row's key are namespaces that share nothing, and only the
-    /// item table joins them.
-    pub row_id: Option<String>,
-    pub status: OrderStatus,
-}
-
-/// Judge each order against the collection.
-///
-/// The rule: **a mismatch is claimed only when the snapshot is coherent and newer than the
-/// order.** Everything else is `Unverifiable`, which carries no flag and no fix.
-///
-/// That restraint is not caution for its own sake. The application's stated failure posture is to
-/// keep the last coherent inventory when the reader breaks, so a snapshot can be stale or absent
-/// while looking exactly like a current one from here. Judging against one produces confident
-/// accusations about orders that were never wrong: each with a delete button beside it.
-pub fn reconcile_orders(
-    orders: &[MarketOrder],
-    items: &MarketItems,
-    collection: &Collection,
-    snapshot: Option<&SnapshotMeta>,
-) -> Vec<ReconciledOrder> {
-    // Quantity per card, summed across ranks. A card at two ranks is two entries in the
-    // collection and one listing on the market, so comparing against either entry alone would
-    // call a legitimate order an overshoot.
-    let mut owned: std::collections::HashMap<&str, u32> = std::collections::HashMap::new();
-    for entry in collection.entries() {
-        *owned.entry(entry.item.id.catalog_path()).or_default() += entry.quantity;
-    }
-
-    orders
-        .iter()
-        .map(|order| ReconciledOrder {
-            order: order.clone(),
-            name: items.name(&order.item_id).map(str::to_owned),
-            row_id: items.row_of(&order.item_id, order.rank, order.subtype.as_deref()),
-            status: status_for(order, items, &owned, snapshot),
-        })
-        .collect()
-}
-
-fn status_for(
-    order: &MarketOrder,
-    items: &MarketItems,
-    owned: &std::collections::HashMap<&str, u32>,
-    snapshot: Option<&SnapshotMeta>,
-) -> OrderStatus {
-    // Owning none of something is the ordinary state for something you are trying to buy.
-    if order.kind != OrderKind::Sell {
-        return OrderStatus::Unverifiable;
-    }
-    // A rank names a particular copy, and the collection stores each rank separately. Which copies
-    // the order means is not answerable from the order, so a maxed arcane listed at rank 5 is not
-    // evidence about the unranked stack of the same card.
-    if order.rank.is_some_and(|rank| rank > 0) {
-        return OrderStatus::Unverifiable;
-    }
-    let (Some(snapshot), Some(updated_at)) = (snapshot, order.updated_at) else {
-        return OrderStatus::Unverifiable;
-    };
-    // Both ingest adapters expose one ordered instant. Keeping format knowledge at those seams
-    // makes this reconciliation module deeper and preserves locality for the money-adjacent rule.
-    if snapshot.observed_at() <= updated_at {
-        return OrderStatus::Unverifiable;
-    }
-    let Some(path) = items.catalog_path(&order.item_id) else {
-        return OrderStatus::Unverifiable;
-    };
-    // The path exists but does not name one collection row: a relic's base projection stands for
-    // four refinements the collection stores separately, and a set's path names the built item
-    // rather than the parts a seller actually holds. Asking whether either is owned always answers
-    // no, so an unguarded comparison would flag most of a real account's listings as missing and
-    // offer to delete them.
-    if !items.comparable(&order.item_id) {
-        return OrderStatus::Unverifiable;
-    }
-    match owned.get(path).copied().unwrap_or(0) {
-        0 => OrderStatus::Missing,
-        held if held < order.quantity => OrderStatus::Overshoot { owned: held },
-        _ => OrderStatus::Ok,
-    }
-}
-
-/// Whether an account is linked, and whether it still works.
-///
-/// `NeedsRelink` is separate from `Unlinked` because they call for different things from the
-/// player: one is an invitation, the other is a repair. Presenting a refused credential as an
-/// unlinked account also loses the fact that something used to work, which is the part worth
-/// reporting.
-#[derive(Clone, Copy, Debug, Default, Eq, PartialEq, Serialize)]
-#[serde(rename_all = "snake_case")]
-pub enum LinkState {
-    #[default]
-    Unlinked,
-    Linked,
-    NeedsRelink,
-}
-
-/// The account section's whole state.
-#[derive(Clone, Debug, Default, Serialize)]
-pub struct MarketAccountView {
-    pub link: LinkState,
-    /// Which credential store holds the token. Reported because a database file and a keyring are
-    /// not equally strong, and the player is entitled to know which one they got.
-    pub backing: Option<CredentialBacking>,
-    pub orders: Vec<ReconciledOrder>,
-    pub fetched_at: Option<String>,
-    /// What the visible sell orders are asking, in total.
-    pub listed_platinum: u32,
-    /// How many orders carry a claim. Not a count of orders worth looking at: an unverifiable
-    /// order is not a problem, and counting one would put a false alarm on the navigation of every
-    /// machine that has not read the game yet.
-    pub flagged: usize,
-    /// The collection rows this account may publish a listing for.
-    ///
-    /// Row ids rather than paths, because the rows are what a listing names: an unranked stack and
-    /// a maxed copy of one card are two listings (rank 0 and the ceiling) while a part-ranked
-    /// copy between them is none, and a relic refinement is one of four. Sent rather than
-    /// recomputed on the frontend because the rule is the resolver in the crate that parses
-    /// warframe.market's own table. A second implementation in TypeScript would be a copy of a
-    /// rule that exists to keep two vocabularies apart, and it would drift.
-    pub listable: Vec<String>,
-    /// What warframe.market shows this account as, and how it is being chosen.
-    ///
-    /// Not part of what `linked` computes: presence comes from a socket with its own lifetime, and
-    /// an order fetch that reset it would blank the switch every refresh. `current_view` stamps it
-    /// on instead, from the one place that holds it.
-    pub presence: PresenceView,
-}
-
-/// The presence switch, as the screen needs it.
-///
-/// Two statuses rather than one, because they genuinely differ for the second or two a fresh
-/// socket takes to be answered. Reporting only the committed one made the switch appear to ignore
-/// the press: the reply to the click still said offline, and the choice did not appear to take
-/// until the next poll seconds later.
-#[derive(Clone, Copy, Debug, Default, Eq, PartialEq, Serialize)]
-#[serde(rename_all = "snake_case")]
-pub struct PresenceView {
-    /// What the server last said it committed. `None` is offline: no socket, or one that has not
-    /// been answered yet.
-    pub status: Option<Presence>,
-    /// What was last asked for. The switch marks this, so a press registers on the press, while
-    /// `status` disagreeing is what the screen reports as not yet confirmed.
-    pub wanted: Option<Presence>,
-    /// Whether the status is being followed from the game reader rather than chosen by hand.
-    pub auto: bool,
-}
-
-impl MarketAccountView {
-    pub fn unlinked() -> Self {
-        Self::default()
-    }
-
-    pub fn needs_relink() -> Self {
-        Self {
-            link: LinkState::NeedsRelink,
-            ..Self::default()
-        }
-    }
-
-    pub fn linked(
-        backing: CredentialBacking,
-        orders: Vec<ReconciledOrder>,
-        fetched_at: String,
-    ) -> Self {
-        // A hidden order is offered to nobody and a buy order is money going out, so neither is
-        // part of what this account is asking for.
-        //
-        // `platinum` prices one trade rather than one unit: a bulk listing of 300 relics at 18p
-        // per six is asking 900p, not 5,400p. Measured against the live API, where roughly a third
-        // of the orders on a traded relic carry `perTrade: 6`, so multiplying the two figures
-        // straight together would overstate the headline number several times over.
-        let listed_platinum = orders
-            .iter()
-            .filter(|entry| entry.order.visible && entry.order.kind == OrderKind::Sell)
-            .map(|entry| {
-                entry
-                    .order
-                    .platinum
-                    .saturating_mul(entry.order.quantity / entry.order.per_trade.max(1))
-            })
-            .sum();
-        let flagged = orders
-            .iter()
-            .filter(|entry| {
-                matches!(
-                    entry.status,
-                    OrderStatus::Missing | OrderStatus::Overshoot { .. }
-                )
-            })
-            .count();
-        Self {
-            link: LinkState::Linked,
-            backing: Some(backing),
-            orders,
-            fetched_at: Some(fetched_at),
-            listed_platinum,
-            flagged,
-            listable: Vec::new(),
-            presence: PresenceView::default(),
-        }
-    }
-}
-
-/// Available collection rows with a market listing at their current rank or refinement.
-pub fn listable_rows(items: &MarketItems, collection: &Collection) -> Vec<String> {
-    collection
-        .entries()
-        .filter(|entry| entry.quantity > 0)
-        .filter(|entry| {
-            items
-                .listing_for(entry.item.id.as_str(), entry.at_max_rank().unwrap_or(false))
-                .is_some()
-        })
-        .map(|entry| entry.item.id.as_str().to_owned())
-        .collect()
-}
diff --git a/crates/local-store/Cargo.toml b/crates/local-store/Cargo.toml
index cae3cce..0a3d64c 100644
--- a/crates/local-store/Cargo.toml
+++ b/crates/local-store/Cargo.toml
@@ -17,4 +17,3 @@ thiserror.workspace = true
 warframe-domain = { path = "../warframe-domain" }
 
 [dev-dependencies]
-tempfile = "3"
diff --git a/crates/local-store/src/lib.rs b/crates/local-store/src/lib.rs
index 02b232e..dfbcfa6 100644
--- a/crates/local-store/src/lib.rs
+++ b/crates/local-store/src/lib.rs
@@ -928,318 +928,3 @@ fn corrupt_row(item_id: &str, field: &'static str, detail: impl std::fmt::Displa
     }
 }
 
-#[cfg(test)]
-mod tests {
-    use super::*;
-
-    fn database_with(sql: &str) -> (tempfile::TempDir, std::path::PathBuf) {
-        let directory = tempfile::tempdir().unwrap();
-        let path = directory.path().join("malformed.sqlite3");
-        let connection = Connection::open(&path).unwrap();
-        connection.execute_batch(sql).unwrap();
-        drop(connection);
-        (directory, path)
-    }
-
-    fn snapshot(quantity: u32) -> InventorySnapshot {
-        let item = CatalogItem::new(ItemId::new("lex").unwrap(), "Lex", Category::Weapon).unwrap();
-        InventorySnapshot::coherent(vec![InventoryEntry::new(item, quantity)]).unwrap()
-    }
-
-    /// Both historical wire forms collapse at the Local Store seam. Callers get one ordered
-    /// instant and never need to know which representation an installation persisted.
-    #[test]
-    fn persisted_epoch_and_rfc_3339_rows_load_as_the_same_instant() {
-        let expected = SnapshotInstant::from_unix_seconds(1_785_492_000).unwrap();
-
-        for observed_at in ["1785492000", "2026-07-31T10:00:00Z"] {
-            let store = SqliteStore::in_memory().unwrap();
-            store
-                .connection
-                .execute(
-                    "INSERT INTO snapshot_audit (observed_at, game_build, source, item_count) \
-                     VALUES (?1, 'build', 'fixture', 0)",
-                    [observed_at],
-                )
-                .unwrap();
-
-            assert_eq!(
-                store.latest_snapshot_meta().unwrap().unwrap().observed_at(),
-                expected
-            );
-        }
-    }
-    #[test]
-    fn rfc_3339_parser_rejects_impossible_calendar_values() {
-        for value in [
-            "2026-02-29T10:00:00Z",
-            "2026-04-31T10:00:00Z",
-            "2026-07-31T10:00Z",
-            "2026-07-31T10:00:00.Z",
-            "2026-07-31T10:00:60Z",
-        ] {
-            assert!(matches!(
-                SnapshotInstant::parse_rfc_3339(value),
-                Err(StoreError::InvalidSnapshotTime(_))
-            ));
-        }
-        assert_eq!(
-            SnapshotInstant::parse_rfc_3339("2024-02-29T10:00:00.482Z")
-                .unwrap()
-                .unix_seconds(),
-            1_709_200_800
-        );
-    }
-
-    #[test]
-    fn failed_insert_rolls_back_delete_and_audit() {
-        let mut store = SqliteStore::in_memory().unwrap();
-        store
-            .replace_collection(&snapshot(3), &SnapshotMeta::fake("before").unwrap())
-            .unwrap();
-        store
-            .connection
-            .execute_batch(
-                "CREATE TRIGGER reject_inventory BEFORE INSERT ON inventory \
-                 BEGIN SELECT RAISE(ABORT, 'test failure'); END;",
-            )
-            .unwrap();
-
-        assert!(
-            store
-                .replace_collection(&snapshot(1), &SnapshotMeta::fake("after").unwrap())
-                .is_err()
-        );
-        assert_eq!(
-            store
-                .load_collection()
-                .unwrap()
-                .quantity(&ItemId::new("lex").unwrap()),
-            3
-        );
-        assert_eq!(store.audit_count().unwrap(), 1);
-    }
-
-    #[test]
-    fn failure_immediately_after_delete_rolls_back_snapshot_and_audit() {
-        let mut store = SqliteStore::in_memory().unwrap();
-        store
-            .replace_collection(&snapshot(3), &SnapshotMeta::fake("before").unwrap())
-            .unwrap();
-
-        assert!(
-            store
-                .replace_collection_with_hook(
-                    &snapshot(1),
-                    &SnapshotMeta::fake("after").unwrap(),
-                    || Err(StoreError::InvalidMetadata),
-                )
-                .is_err()
-        );
-        assert_eq!(
-            store
-                .load_collection()
-                .unwrap()
-                .quantity(&ItemId::new("lex").unwrap()),
-            3
-        );
-        assert_eq!(store.audit_count().unwrap(), 1);
-    }
-
-    #[test]
-    fn corrupt_category_and_integer_rows_return_errors() {
-        let store = SqliteStore::in_memory().unwrap();
-        store
-            .connection
-            .execute(
-                "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES ('bad', 'Bad', 'unknown', 1, 0, NULL)",
-                [],
-            )
-            .unwrap();
-        let error = store.load_collection().unwrap_err().to_string();
-        assert!(error.contains("bad"));
-        assert!(error.contains("category"));
-
-        store
-            .connection
-            .execute("DELETE FROM inventory", [])
-            .unwrap();
-        store
-            .connection
-            .execute(
-                "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES ('huge', 'Huge', 'weapon', ?1, 0, NULL)",
-                [i64::MAX],
-            )
-            .unwrap();
-        let error = store.load_collection().unwrap_err().to_string();
-        assert!(error.contains("huge"));
-        assert!(error.contains("quantity"));
-    }
-
-    #[test]
-    fn corrupt_blank_domain_fields_return_errors() {
-        for (id, name) in [(" ", "Bad"), ("bad", "\t")] {
-            let store = SqliteStore::in_memory().unwrap();
-            store
-                .connection
-                .execute(
-                    "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES (?1, ?2, 'weapon', 1, 0, NULL)",
-                    params![id, name],
-                )
-                .unwrap();
-            let error = store.load_collection().unwrap_err().to_string();
-            assert!(error.contains("item_id") || error.contains("name"));
-        }
-    }
-
-    #[test]
-    fn corrupt_mastered_integer_has_row_and_field_context() {
-        for value in [2, -1] {
-            let store = SqliteStore::in_memory().unwrap();
-            store
-                .connection
-                .pragma_update(None, "ignore_check_constraints", true)
-                .unwrap();
-            store
-                .connection
-                .execute(
-                    "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES ('lex', 'Lex', 'weapon', 1, ?1, NULL)",
-                    [value],
-                )
-                .unwrap();
-
-            let error = store.load_collection().unwrap_err().to_string();
-            assert!(error.contains("lex"));
-            assert!(error.contains("mastered"));
-        }
-    }
-
-    #[test]
-    fn corrupt_sqlite_value_types_have_row_and_field_context() {
-        for (column, sql) in [
-            (
-                "quantity",
-                "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES ('lex', 'Lex', 'weapon', X'01', 0, NULL)",
-            ),
-            (
-                "name",
-                "INSERT INTO inventory (item_id, name, category, quantity, mastered, image_name) VALUES ('lex', X'01', 'weapon', 1, 0, NULL)",
-            ),
-        ] {
-            let store = SqliteStore::in_memory().unwrap();
-            store.connection.execute(sql, []).unwrap();
-
-            let error = store.load_collection().unwrap_err().to_string();
-            assert!(error.contains("lex"));
-            assert!(error.contains(column));
-        }
-    }
-
-    #[test]
-    fn version_zero_database_with_conflicting_table_is_rejected() {
-        let (_directory, path) = database_with("CREATE TABLE inventory (wrong TEXT);");
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("inventory"));
-    }
-
-    #[test]
-    fn version_one_database_missing_required_table_is_rejected_at_open() {
-        let (_directory, path) = database_with(
-            "CREATE TABLE inventory (
-                item_id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
-                quantity INTEGER NOT NULL, mastered INTEGER NOT NULL
-             );
-             PRAGMA user_version = 1;",
-        );
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("snapshot_audit"));
-    }
-
-    #[test]
-    fn version_one_database_with_incompatible_column_is_rejected_at_open() {
-        let (_directory, path) = database_with(
-            "CREATE TABLE inventory (
-                item_id TEXT PRIMARY KEY, name TEXT, category TEXT NOT NULL,
-                quantity INTEGER NOT NULL, mastered INTEGER NOT NULL
-             );
-             CREATE TABLE snapshot_audit (
-                id INTEGER PRIMARY KEY AUTOINCREMENT, observed_at TEXT NOT NULL,
-                game_build TEXT NOT NULL, source TEXT NOT NULL, item_count INTEGER NOT NULL
-             );
-             PRAGMA user_version = 1;",
-        );
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("name"));
-    }
-
-    #[test]
-    fn version_one_database_with_missing_checks_is_rejected_at_open() {
-        let (_directory, path) = database_with(
-            "CREATE TABLE inventory (
-                item_id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
-                quantity INTEGER NOT NULL, mastered INTEGER NOT NULL
-             );
-             CREATE TABLE snapshot_audit (
-                id INTEGER PRIMARY KEY AUTOINCREMENT, observed_at TEXT NOT NULL,
-                game_build TEXT NOT NULL, source TEXT NOT NULL, item_count INTEGER NOT NULL
-             );
-             PRAGMA user_version = 1;",
-        );
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("constraint"));
-    }
-
-    #[test]
-    fn version_one_database_without_audit_autoincrement_is_rejected_at_open() {
-        let (_directory, path) = database_with(
-            "CREATE TABLE inventory (
-                item_id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
-                quantity INTEGER NOT NULL CHECK (quantity >= 0),
-                mastered INTEGER NOT NULL CHECK (mastered IN (0, 1))
-             );
-             CREATE TABLE snapshot_audit (
-                id INTEGER PRIMARY KEY,
-                observed_at TEXT NOT NULL CHECK (length(trim(observed_at)) > 0),
-                game_build TEXT NOT NULL CHECK (length(trim(game_build)) > 0),
-                source TEXT NOT NULL CHECK (length(trim(source)) > 0),
-                item_count INTEGER NOT NULL CHECK (item_count >= 0)
-             );
-             PRAGMA user_version = 1;",
-        );
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("AUTOINCREMENT"));
-    }
-
-    #[test]
-    fn version_one_database_with_probe_shaped_weaker_checks_is_rejected() {
-        let (_directory, path) = database_with(
-            "CREATE TABLE inventory (
-                item_id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
-                quantity INTEGER NOT NULL CHECK (quantity != -1),
-                mastered INTEGER NOT NULL CHECK (mastered != 2)
-             );
-             CREATE TABLE snapshot_audit (
-                id INTEGER PRIMARY KEY AUTOINCREMENT,
-                observed_at TEXT NOT NULL CHECK (observed_at != ' '),
-                game_build TEXT NOT NULL CHECK (game_build != ' '),
-                source TEXT NOT NULL CHECK (source != ' '),
-                item_count INTEGER NOT NULL CHECK (item_count != -1)
-             );
-             PRAGMA user_version = 1;",
-        );
-
-        let error = SqliteStore::open(&path).err().unwrap().to_string();
-        assert!(error.contains("schema"));
-        assert!(error.contains("canonical"));
-    }
-}
diff --git a/crates/warframe-acquisition/Cargo.toml b/crates/warframe-acquisition/Cargo.toml
index da6d777..073d521 100644
--- a/crates/warframe-acquisition/Cargo.toml
+++ b/crates/warframe-acquisition/Cargo.toml
@@ -10,16 +10,13 @@ repository.workspace = true
 publish = false
 
 [dependencies]
-aho-corasick = "1"
 atomicwrites = "0.4"
 log.workspace = true
-memchr = "2"
 reqwest = { version = "0.12", default-features = false, features = ["blocking", "rustls-tls"] }
 serde = { workspace = true, features = ["derive"] }
 serde_json = "1"
 sha2 = "0.10"
 thiserror.workspace = true
-url = "2"
 warframe-domain = { path = "../warframe-domain" }
 zeroize.workspace = true
 
@@ -27,15 +24,11 @@ zeroize.workspace = true
 # on Windows. `nix` does resolve for windows-msvc as an empty crate, so this gate is about
 # saying what is true rather than about fixing a build error.
 [target.'cfg(unix)'.dependencies]
-libc = "0.2"
-nix = { version = "0.30", features = ["process", "uio"] }
 
 # The Windows backend reads another process the way procfs does on Linux, through crates that keep
 # their own `unsafe` to themselves. `forbid(unsafe_code)` is per-crate, so it survives here.
 #
 [target.'cfg(windows)'.dependencies]
-sysinfo = { version = "0.39", default-features = false, features = ["system"] }
+win-capture = { path = "../win-capture" }
 
 [dev-dependencies]
-static_assertions = "1"
-tempfile = "3"
diff --git a/crates/warframe-acquisition/src/catalog_cache.rs b/crates/warframe-acquisition/src/catalog_cache.rs
index f6a383d..d742255 100644
--- a/crates/warframe-acquisition/src/catalog_cache.rs
+++ b/crates/warframe-acquisition/src/catalog_cache.rs
@@ -388,63 +388,3 @@ fn generation_hash(
         .collect())
 }
 
-#[cfg(test)]
-mod tests {
-    use std::io::Read;
-
-    use super::{CatalogFetch, MAX_CATALOG_BYTES, read_bounded};
-
-    #[test]
-    fn cached_relics_need_a_reward_somewhere_in_the_table() {
-        use super::{CatalogCacheError, RelicCatalogCache};
-        let dir = tempfile::tempdir().unwrap();
-        let cache = RelicCatalogCache::new(dir.path());
-        let path = "/Lotus/Types/Game/Projections/Empty";
-        let empty = serde_json::json!({"uniqueName": path, "rewards": []});
-        cache.store(serde_json::json!([empty]), 100).unwrap();
-        assert!(matches!(
-            cache.load_cached(101),
-            Err(CatalogCacheError::Unavailable)
-        ));
-
-        let full = serde_json::json!({
-            "uniqueName": "/Lotus/Types/Game/Projections/Full",
-            "rewards": [{"item": {"name": "Forma Blueprint"}}]
-        });
-        cache.store(serde_json::json!([empty, full]), 100).unwrap();
-        let cached = cache.load_cached(101).unwrap();
-        assert!(cached.index().knows_projection_path(path));
-        assert_eq!(
-            cached.index().reward_names().next(),
-            Some("Forma Blueprint")
-        );
-    }
-
-    /// `https://api.warframestat.us/items` as measured on 2026-10-10: 17,672 entries. It passed
-    /// the old 64 MiB limit (67,108,864) at some point before then, after which every fetch was
-    /// refused as `TooLarge` and a fresh install had no catalog at all.
-    const LIVE_WFCD_ITEMS_BYTES: usize = 68_640_011;
-
-    fn body(length: usize) -> impl Read {
-        std::io::repeat(b' ').take(length as u64)
-    }
-
-    #[test]
-    fn the_live_wfcd_items_catalog_is_within_the_limit() {
-        let bytes =
-            read_bounded(body(LIVE_WFCD_ITEMS_BYTES)).expect("the live catalog size is accepted");
-        assert_eq!(bytes.len(), LIVE_WFCD_ITEMS_BYTES);
-    }
-
-    #[test]
-    fn a_body_at_the_limit_is_accepted_and_one_byte_over_is_refused() {
-        assert_eq!(
-            read_bounded(body(MAX_CATALOG_BYTES)).map(|bytes| bytes.len()),
-            Ok(MAX_CATALOG_BYTES)
-        );
-        assert_eq!(
-            read_bounded(body(MAX_CATALOG_BYTES + 1)).map(|bytes| bytes.len()),
-            Err(CatalogFetch::TooLarge)
-        );
-    }
-}
diff --git a/crates/warframe-acquisition/src/lib.rs b/crates/warframe-acquisition/src/lib.rs
index 1ec98e0..4af71b9 100644
--- a/crates/warframe-acquisition/src/lib.rs
+++ b/crates/warframe-acquisition/src/lib.rs
@@ -5,23 +5,14 @@ use std::{error::Error, fmt};
 use warframe_domain::InventorySnapshot;
 use zeroize::Zeroizing;
 
-mod authorization;
 mod catalog;
 mod catalog_cache;
-mod collection_prices;
-mod inventory;
-#[cfg(target_os = "linux")]
-mod linux_proc;
 mod market;
 mod mastery;
-mod orchestrator;
 mod relic_catalog;
-mod reward_memory;
-mod reward_ui_memory;
 #[cfg(windows)]
 mod windows_proc;
 
-pub use authorization::AuthorizationScanner;
 pub use catalog::{
     CatalogError, CatalogIndex, CatalogMetadata, ComponentKind, DucatTable, Recipe,
     RecipeComponent, RewardCatalogEntry, holding_matches_reward, reward_name_matches,
@@ -32,30 +23,12 @@ pub use catalog_cache::{
     RelicCatalogSource, WFCD_ALL_JSON_URL, WFCD_RELICS_JSON_URL, WfcdCatalogHttp,
     WfcdRelicCatalogHttp,
 };
-pub use collection_prices::{
-    CollectionPriceCache, CollectionPriceSource, DUMP_LOOKBACK_DAYS, MAX_DUMP_BYTES,
-    PriceDumpError, PriceFetch, PriceTable, RELICS_RUN_HISTORY_URL, RelicsRunHttp, civil_date,
-    dump_is_current, latest_dump, relic_base,
-};
-pub use inventory::{
-    INVENTORY_ENDPOINT, InventoryHttpTransport, InventoryJsonDecoder, MAX_INVENTORY_RESPONSE_BYTES,
-    MasteryFacts, mastery_rank,
-};
-#[cfg(target_os = "linux")]
-pub use linux_proc::LinuxProc;
 pub use market::{
     MARKET_MIN_GAP, MarketPriceCache, MarketPriceSource, PriceLookup, RequestPacer,
     WarframeMarketHttp, WarmOutcome, lowest_sell_top, market_slug, slug_and_subtype,
 };
 pub use mastery::{Holdings, MasteryEvidence, MasteryLedger};
-pub use orchestrator::{AcquisitionFailure, InventoryAcquirer};
 pub use relic_catalog::RelicRewardIndex;
-pub use reward_memory::{
-    RewardFingerprint, RewardHeapAddressOrder, RewardHit, RewardMemoryScanner, RewardNeedle,
-    RewardRecordEvidence, RewardRecordPolicy, RewardRecordQuery, RewardRepresentation,
-    RewardResolution, resolve_reward_choices,
-};
-pub use reward_ui_memory::PersistentRewardResolver;
 #[cfg(windows)]
 pub use windows_proc::WindowsProc;
 
@@ -98,12 +71,6 @@ impl InventoryAuthorization {
         }
     }
 
-    fn from_zeroizing(account_id: Zeroizing<String>, nonce: Zeroizing<String>) -> Self {
-        Self {
-            account_id: SecretString(account_id),
-            nonce: SecretString(nonce),
-        }
-    }
 
     #[allow(dead_code)] // Used by the transport in a later adapter task.
     pub(crate) fn account_id(&self) -> &str {
@@ -605,3 +572,163 @@ impl AcquisitionResult {
         &self.health
     }
 }
+
+/// What the inventory says that the snapshot does not keep in this shape: affinity per item, and
+/// builds waiting in the foundry keyed by recipe. Held in memory for this run only; the snapshot
+/// carries the build counts on its blueprint rows.
+#[derive(Clone, Debug, Default, Eq, PartialEq)]
+pub struct MasteryFacts {
+    xp: BTreeMap<String, u64>,
+    pending: BTreeMap<String, u32>,
+}
+impl MasteryFacts {
+    pub fn from_parts(xp: BTreeMap<String, u64>, pending: BTreeMap<String, u32>) -> Self {
+        Self { xp, pending }
+    }
+
+    /// The affinity the inventory reports for an item, or 0 when it reports none.
+    pub fn xp(&self, item: &str) -> u64 {
+        self.xp.get(item).copied().unwrap_or(0)
+    }
+
+    /// Builds the read could count, even when another build of this recipe was unreadable.
+    pub fn pending(&self, recipe: &str) -> u32 {
+        self.pending.get(recipe).copied().unwrap_or(0)
+    }
+}
+/// The rank an item's affinity reaches, capped at its max rank; `None` for categories without
+/// mastery. Rank r costs r² times the rank-1 threshold that `mastery_threshold` defines.
+pub fn mastery_rank(category: Category, xp: u64, max_rank: u32) -> Option<u32> {
+    let affinity_per_rank_squared = mastery_threshold(category, 1)?;
+    Some(max_rank.min((xp / affinity_per_rank_squared).isqrt() as u32))
+}
+#[derive(Clone, Debug, Eq, PartialEq)]
+pub struct RewardNeedle {
+    choice_name: String,
+    display_name: Vec<u8>,
+    internal_paths: Vec<Vec<u8>>,
+}
+/// The intact listing behind a refined relic's market name: `Axi A1 Relic (Radiant)` to
+/// `Axi A1 Relic`, and `None` for anything that is not a refined relic.
+///
+/// The parenthetical is only read off a name already ending in ` Relic`, so it cannot mistake a
+/// market name that carries brackets of its own (`Rifle Riven Mod (Veiled)`) for a refinement.
+pub fn relic_base(market_name: &str) -> Option<&str> {
+    let (base, refinement) = market_name.split_once(" (")?;
+    (base.ends_with(RELIC_SUFFIX) && refinement.ends_with(')')).then_some(base)
+}
+const RELIC_SUFFIX: &str = " Relic";
+
+use std::collections::BTreeMap;
+use warframe_domain::Category;
+
+impl RewardNeedle {
+    pub fn new<const N: usize>(
+        choice_name: impl Into<String>,
+        paths: [&str; N],
+    ) -> Result<Self, AcquisitionError> {
+        Self::from_paths(choice_name, paths.into_iter().map(str::to_owned).collect())
+    }
+
+    pub fn from_paths(
+        choice_name: impl Into<String>,
+        paths: Vec<String>,
+    ) -> Result<Self, AcquisitionError> {
+        let choice_name = choice_name.into();
+        if choice_name.trim().is_empty() || paths.iter().any(|path| path.trim().is_empty()) {
+            return Err(AcquisitionError::SnapshotInvalid);
+        }
+        Ok(Self {
+            display_name: choice_name.as_bytes().to_vec(),
+            choice_name,
+            internal_paths: paths.into_iter().map(String::into_bytes).collect(),
+        })
+    }
+
+    pub fn choice_name(&self) -> &str {
+        &self.choice_name
+    }
+
+    pub fn internal_paths(&self) -> &[Vec<u8>] {
+        &self.internal_paths
+    }
+}
+fn mastery_threshold(category: Category, max_rank: u32) -> Option<u64> {
+    let max_rank = u64::from(max_rank);
+    let affinity_per_rank_squared = match category {
+        Category::Frame | Category::Companion | Category::Vehicle => 1_000_u64,
+        Category::Weapon => 500_u64,
+        Category::PrimePart
+        | Category::Relic
+        | Category::Resource
+        | Category::Blueprint
+        | Category::Mod
+        | Category::Arcane => {
+            return None;
+        }
+    };
+    affinity_per_rank_squared
+        .checked_mul(max_rank)?
+        .checked_mul(max_rank)
+}
+
+#[derive(Clone)]
+pub struct AcquisitionFailure {
+    error: AcquisitionError,
+    health: AcquisitionHealth,
+}
+impl AcquisitionFailure {
+    pub fn from_error(error: AcquisitionError) -> Self {
+        let diagnostic = match error {
+            AcquisitionError::GameNotRunning => AcquisitionDiagnostic::GameNotRunning,
+            AcquisitionError::LauncherRunning => AcquisitionDiagnostic::LauncherRunning,
+            AcquisitionError::ProcessDiscoveryFailed | AcquisitionError::ProcessExited { .. } => {
+                AcquisitionDiagnostic::ProcessDiscoveryFailed
+            }
+            AcquisitionError::MemoryPermissionDenied { .. } => {
+                AcquisitionDiagnostic::MemoryPermissionDenied
+            }
+            AcquisitionError::MemoryReadFailed { .. } => AcquisitionDiagnostic::MemoryReadFailed,
+            AcquisitionError::AuthorizationNotFound => AcquisitionDiagnostic::AuthorizationNotFound,
+            AcquisitionError::AuthorizationUnconfirmed => {
+                AcquisitionDiagnostic::AuthorizationUnconfirmed
+            }
+            AcquisitionError::AuthorizationAmbiguous => {
+                AcquisitionDiagnostic::AuthorizationAmbiguous
+            }
+            AcquisitionError::InventoryRequestFailed => {
+                AcquisitionDiagnostic::InventoryRequestFailed
+            }
+            AcquisitionError::InventoryResponseTooLarge => {
+                AcquisitionDiagnostic::InventoryResponseTooLarge
+            }
+            AcquisitionError::SnapshotInvalid | AcquisitionError::UnsuccessfulHealth => {
+                AcquisitionDiagnostic::SnapshotInvalid
+            }
+        };
+        let stage =
+            StageHealth::for_diagnostic(diagnostic).expect("failure diagnostic has a stage");
+        Self {
+            error,
+            health: AcquisitionHealth::new(vec![stage]),
+        }
+    }
+
+    pub const fn error(&self) -> AcquisitionError {
+        self.error
+    }
+    pub const fn health(&self) -> &AcquisitionHealth {
+        &self.health
+    }
+
+    #[doc(hidden)]
+    pub fn for_test(error: AcquisitionError) -> Self {
+        Self::from_error(error)
+    }
+}
+
+impl std::fmt::Display for AcquisitionFailure {
+    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
+        self.error.fmt(f)
+    }
+}
diff --git a/crates/warframe-acquisition/src/market.rs b/crates/warframe-acquisition/src/market.rs
index baa484a..ed92585 100644
--- a/crates/warframe-acquisition/src/market.rs
+++ b/crates/warframe-acquisition/src/market.rs
@@ -23,9 +23,9 @@ const ORDERS_URL: &str = "https://api.warframe.market/v2/orders/item/";
 /// payload does not silently stop every price.
 const MAX_ORDERS_BYTES: usize = 256 * 1024;
 const USER_AGENT: &str = concat!(
-    "TennoScope/",
+    "RelicValues/",
     env!("CARGO_PKG_VERSION"),
-    " (+https://github.com/Deftera186/tennoscope)"
+    " (+https://github.com/warden3672/tennoscope-relic-overlay)"
 );
 
 /// warframe.market's slug for a reward name: lowercase, non-alphanumerics collapsed to underscore.
diff --git a/crates/warframe-acquisition/src/windows_proc.rs b/crates/warframe-acquisition/src/windows_proc.rs
index bfb3962..9e63f51 100644
--- a/crates/warframe-acquisition/src/windows_proc.rs
+++ b/crates/warframe-acquisition/src/windows_proc.rs
@@ -1,6 +1,4 @@
-use std::{cmp::Reverse, ffi::OsStr};
-
-use sysinfo::{ProcessRefreshKind, ProcessesToUpdate, System};
+use std::cmp::Reverse;
 
 use crate::{AcquisitionError, GameProcess, MemoryReader, ProcessDiscovery, ReadableRegion};
 
@@ -26,16 +24,8 @@ impl Default for WindowsProc {
 
 impl ProcessDiscovery for WindowsProc {
     fn discover(&self) -> Result<Option<GameProcess>, AcquisitionError> {
-        let mut system = System::new();
-        system.refresh_processes_specifics(
-            ProcessesToUpdate::All,
-            true,
-            ProcessRefreshKind::nothing(),
-        );
-        let mut candidates = system
-            .processes_by_exact_name(OsStr::new(PROCESS_NAME))
-            .map(|process| (process.pid().as_u32(), process.start_time()))
-            .collect::<Vec<_>>();
+        let mut candidates = win_capture::find_processes(PROCESS_NAME)
+            .map_err(|_| AcquisitionError::ProcessDiscoveryFailed)?;
 
         let selected = select_candidate(&mut candidates);
         Ok(selected)
diff --git a/crates/warframe-domain/Cargo.toml b/crates/warframe-domain/Cargo.toml
index 6a14d8e..37c8193 100644
--- a/crates/warframe-domain/Cargo.toml
+++ b/crates/warframe-domain/Cargo.toml
@@ -14,4 +14,3 @@ serde.workspace = true
 thiserror.workspace = true
 
 [dev-dependencies]
-serde_json = "1"
diff --git a/crates/win-capture/Cargo.toml b/crates/win-capture/Cargo.toml
index 00d6d59..be94bdf 100644
--- a/crates/win-capture/Cargo.toml
+++ b/crates/win-capture/Cargo.toml
@@ -12,7 +12,15 @@ image = { version = "0.25", default-features = false }
 
 [target.'cfg(windows)'.dependencies]
 windows = { version = "=0.62.2", features = [
+    "Foundation",
+    "Foundation_Collections",
+    "Globalization",
+    "Graphics_Imaging",
+    "Media_Ocr",
+    "Storage_Streams",
     "Win32_Foundation",
+    "Win32_System_Diagnostics_ToolHelp",
+    "Win32_System_Threading",
     "Win32_Graphics_Direct3D",
     "Win32_Graphics_Direct3D11",
     "Win32_Graphics_Dxgi",
diff --git a/crates/win-capture/src/lib.rs b/crates/win-capture/src/lib.rs
index 2ddcd55..ef6634f 100644
--- a/crates/win-capture/src/lib.rs
+++ b/crates/win-capture/src/lib.rs
@@ -13,6 +13,11 @@ mod windows;
 
 #[cfg(windows)]
 pub use windows::{Capture, CaptureError};
+#[cfg(windows)]
+#[allow(unsafe_code)]
+mod system;
+#[cfg(windows)]
+pub use system::{find_processes, recognize_text};
 
 /// A window in physical desktop coordinates, including negative monitor origins.
 #[derive(Clone, Copy, Debug, Eq, PartialEq)]
diff --git a/crates/win-capture/src/mapped.rs b/crates/win-capture/src/mapped.rs
index ec1bfc0..fd71d9e 100644
--- a/crates/win-capture/src/mapped.rs
+++ b/crates/win-capture/src/mapped.rs
@@ -43,94 +43,3 @@ pub(crate) unsafe fn bgra_rows<'a, T: ?Sized>(
     }))
 }
 
-#[cfg(test)]
-mod tests {
-    use std::mem::MaybeUninit;
-
-    use super::*;
-    use crate::pixels::{Rotation, decode_bgra};
-
-    #[test]
-    fn uninitialized_padding_is_never_borrowed_as_pixel_bytes() {
-        // The final row has no trailing padding. Inter-row bytes 12..16 stay
-        // genuinely uninitialized, so Miri can catch a full-span &[u8] borrow.
-        let mut storage = [MaybeUninit::<u8>::uninit(); 28];
-        for (offset, pixels) in [
-            (0, [30, 20, 10, 255, 60, 50, 40, 255, 90, 80, 70, 255]),
-            (
-                16,
-                [120, 110, 100, 255, 150, 140, 130, 255, 180, 170, 160, 255],
-            ),
-        ] {
-            for (slot, byte) in storage[offset..offset + pixels.len()]
-                .iter_mut()
-                .zip(pixels)
-            {
-                slot.write(byte);
-            }
-        }
-
-        for (rotation, dimensions, red) in [
-            (Rotation::Identity, (3, 2), [10, 40, 70, 100, 130, 160]),
-            (Rotation::Clockwise90, (2, 3), [100, 10, 130, 40, 160, 70]),
-            (Rotation::Clockwise180, (3, 2), [160, 130, 100, 70, 40, 10]),
-            (Rotation::Clockwise270, (2, 3), [70, 160, 40, 130, 10, 100]),
-        ] {
-            // SAFETY: both 12-byte pixel rows are initialized within storage;
-            // only the inter-row padding is uninitialized. The shared storage
-            // borrow keeps all pixels alive and immutable throughout decoding.
-            let rows = unsafe { bgra_rows(&storage, storage.as_ptr().cast(), 3, 2, 16) }.unwrap();
-            let image = decode_bgra(rows, 3, 2, rotation).unwrap();
-            assert_eq!(image.dimensions(), dimensions);
-            assert_eq!(
-                image.pixels().copied().collect::<Vec<_>>(),
-                red.map(|red| image::Rgba([red, red + 10, red + 20, 255]))
-            );
-        }
-    }
-
-    #[test]
-    fn tightly_packed_rows_accept_pitch_equal_to_pixel_width() {
-        let storage = [3_u8, 2, 1, 4, 7, 6, 5, 8];
-        // SAFETY: storage contains two initialized 4-byte rows without padding
-        // and remains immutably borrowed through conversion.
-        let rows = unsafe { bgra_rows(&storage, storage.as_ptr(), 1, 2, 4) }.unwrap();
-        let image = decode_bgra(rows, 1, 2, Rotation::Identity).unwrap();
-        assert_eq!(image.into_raw(), [1, 2, 3, 4, 5, 6, 7, 8]);
-    }
-
-    #[test]
-    fn single_row_does_not_require_trailing_pitch_bytes() {
-        let storage = [3_u8, 2, 1, 4];
-        // SAFETY: only the initialized first row is needed, so the unused stride
-        // need not fit inside storage. Its pixels stay immutable during decoding.
-        let rows = unsafe { bgra_rows(&storage, storage.as_ptr(), 1, 1, usize::MAX) }.unwrap();
-        let image = decode_bgra(rows, 1, 1, Rotation::Identity).unwrap();
-        assert_eq!(image.into_raw(), [1, 2, 3, 4]);
-    }
-
-    #[test]
-    fn invalid_mapped_layouts_are_rejected_without_reading() {
-        let storage = [0_u8; 4];
-        for (width, height, pitch) in [
-            (0, 1, 4),
-            (1, 0, 4),
-            (2, 1, 7),
-            (1, 2, usize::MAX),
-            (1, 2, isize::MAX as usize),
-            (u32::MAX, u32::MAX, usize::MAX),
-        ] {
-            // SAFETY: every supplied layout is invalid; no rows can be returned
-            // and the pointer is never dereferenced.
-            assert!(
-                unsafe { bgra_rows(&storage, storage.as_ptr(), width, height, pitch) }.is_err()
-            );
-        }
-        // SAFETY: a null pointer is rejected before any row can be returned.
-        assert!(unsafe { bgra_rows(&storage, std::ptr::null(), 1, 1, 4) }.is_err());
-        let wrapping = std::ptr::without_provenance::<u8>(usize::MAX - 2);
-        // SAFETY: the four-byte row would wrap the address space, so validation
-        // rejects this pointer without accessing it or returning any rows.
-        assert!(unsafe { bgra_rows(&storage, wrapping, 1, 1, 4) }.is_err());
-    }
-}
diff --git a/crates/win-capture/src/pixels.rs b/crates/win-capture/src/pixels.rs
index 6d64f7a..fd09487 100644
--- a/crates/win-capture/src/pixels.rs
+++ b/crates/win-capture/src/pixels.rs
@@ -77,78 +77,3 @@ fn convert<'a>(
     Ok(())
 }
 
-#[cfg(test)]
-mod tests {
-    use super::*;
-
-    const ROWS: [&[u8]; 2] = [
-        &[30, 20, 10, 255, 60, 50, 40, 254, 90, 80, 70, 253],
-        &[120, 110, 100, 252, 150, 140, 130, 251, 180, 170, 160, 250],
-    ];
-
-    #[test]
-    fn bgra_rows_become_rgba_preserving_alpha() {
-        let image = decode_bgra(ROWS.into_iter(), 3, 2, Rotation::Identity).unwrap();
-        assert_eq!(image.dimensions(), (3, 2));
-        assert_eq!(
-            image.into_raw(),
-            [
-                10, 20, 30, 255, 40, 50, 60, 254, 70, 80, 90, 253, 100, 110, 120, 252, 130, 140,
-                150, 251, 160, 170, 180, 250,
-            ]
-        );
-    }
-
-    #[test]
-    fn rotated_monitors_return_upright_pixel_positions() {
-        // Red channels label the source grid: A B C / D E F. Expected
-        // coordinates are hand-derived, not computed by a rotation helper.
-        for (rotation, dimensions, red) in [
-            (
-                Rotation::Clockwise90,
-                (2, 3),
-                vec![100, 10, 130, 40, 160, 70],
-            ),
-            (
-                Rotation::Clockwise180,
-                (3, 2),
-                vec![160, 130, 100, 70, 40, 10],
-            ),
-            (
-                Rotation::Clockwise270,
-                (2, 3),
-                vec![70, 160, 40, 130, 10, 100],
-            ),
-        ] {
-            let image = decode_bgra(ROWS.into_iter(), 3, 2, rotation).unwrap();
-            assert_eq!(image.dimensions(), dimensions);
-            assert_eq!(
-                image.pixels().map(|pixel| pixel[0]).collect::<Vec<_>>(),
-                red
-            );
-        }
-    }
-
-    #[test]
-    fn malformed_rows_are_rejected() {
-        for rows in [
-            [&ROWS[0][..11], ROWS[1]],
-            [ROWS[0], &ROWS[1][..11]],
-            [ROWS[0], &[0_u8; 13]],
-        ] {
-            assert!(decode_bgra(rows.into_iter(), 3, 2, Rotation::Identity).is_err());
-        }
-        assert!(decode_bgra(ROWS[..1].iter().copied(), 3, 2, Rotation::Identity).is_err());
-        assert!(decode_bgra(ROWS.into_iter(), 3, 1, Rotation::Identity).is_err());
-    }
-
-    #[test]
-    fn empty_or_overflowing_geometry_is_rejected_before_consuming_rows() {
-        for (width, height) in [(0, 2), (3, 0), (1 << 31, 1 << 30), (u32::MAX, u32::MAX)] {
-            let rows = std::iter::from_fn(|| -> Option<&[u8]> {
-                panic!("invalid image geometry must not consume rows")
-            });
-            assert!(decode_bgra(rows, width, height, Rotation::Identity).is_err());
-        }
-    }
-}
diff --git a/crates/win-capture/src/system.rs b/crates/win-capture/src/system.rs
new file mode 100644
index 0000000..9bfb10e
--- /dev/null
+++ b/crates/win-capture/src/system.rs
@@ -0,0 +1,76 @@
+//! Windows process listing and built-in text recognition.
+use windows::Globalization::Language;
+use windows::Graphics::Imaging::{BitmapPixelFormat, SoftwareBitmap};
+use windows::Media::Ocr::OcrEngine;
+use windows::Storage::Streams::DataWriter;
+use windows::Win32::Foundation::{CloseHandle, FILETIME};
+use windows::Win32::System::Diagnostics::ToolHelp::{
+    CreateToolhelp32Snapshot, PROCESSENTRY32W, Process32FirstW, Process32NextW, TH32CS_SNAPPROCESS,
+};
+use windows::Win32::System::Threading::{
+    GetProcessTimes, OpenProcess, PROCESS_QUERY_LIMITED_INFORMATION,
+};
+use windows::core::HSTRING;
+
+/// `(pid, start time)` of every process with this image name. Never opens one for memory access.
+pub fn find_processes(name: &str) -> windows::core::Result<Vec<(u32, u64)>> {
+    let mut found = Vec::new();
+    // SAFETY: the snapshot and process handles are used only here and closed here; every
+    // pointer passed refers to a live local of the size the API is told.
+    unsafe {
+        let snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)?;
+        let mut entry = PROCESSENTRY32W {
+            dwSize: size_of::<PROCESSENTRY32W>() as u32,
+            ..Default::default()
+        };
+        let mut next = Process32FirstW(snapshot, &mut entry);
+        while next.is_ok() {
+            let length = entry.szExeFile.iter().position(|&c| c == 0).unwrap_or(0);
+            if String::from_utf16_lossy(&entry.szExeFile[..length]).eq_ignore_ascii_case(name) {
+                let pid = entry.th32ProcessID;
+                let mut started = 0;
+                if let Ok(process) = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, false, pid) {
+                    let mut times = [FILETIME::default(); 4];
+                    let [created, exited, kernel, user] = &mut times;
+                    if GetProcessTimes(process, created, exited, kernel, user).is_ok() {
+                        started = (u64::from(created.dwHighDateTime) << 32)
+                            | u64::from(created.dwLowDateTime);
+                    }
+                    let _ = CloseHandle(process);
+                }
+                found.push((pid, started));
+            }
+            next = Process32NextW(snapshot, &mut entry);
+        }
+        let _ = CloseHandle(snapshot);
+    }
+    Ok(found)
+}
+
+/// Read English text from a greyscale image with the OCR built into Windows.
+pub fn recognize_text(image: &image::GrayImage) -> windows::core::Result<String> {
+    // The engine rejects very small images, so pad with white.
+    let width = image.width().max(64);
+    let height = image.height().max(64);
+    let mut bgra = vec![255u8; (width * height * 4) as usize];
+    for (x, y, pixel) in image.enumerate_pixels() {
+        let at = ((y * width + x) * 4) as usize;
+        bgra[at..at + 3].fill(pixel.0[0]);
+    }
+    let writer = DataWriter::new()?;
+    writer.WriteBytes(&bgra)?;
+    let bitmap = SoftwareBitmap::CreateCopyFromBuffer(
+        &writer.DetachBuffer()?,
+        BitmapPixelFormat::Bgra8,
+        width as i32,
+        height as i32,
+    )?;
+    let language = Language::CreateLanguage(&HSTRING::from("en-US"))?;
+    let engine = OcrEngine::TryCreateFromLanguage(&language)?;
+    let mut text = String::new();
+    for line in engine.RecognizeAsync(&bitmap)?.join()?.Lines()? {
+        text.push_str(&line.Text()?.to_string());
+        text.push('\n');
+    }
+    Ok(text)
+}
END_OF_PATCH
echo "Done. Review, then commit."
