# Third-party notices and attribution

TennoScope is licensed under GPL-3.0-only. This file identifies external data and prior art; it does not change the project's license.

## WFCD Warframe Items

At runtime the application fetches the item catalog from `https://api.warframestat.us/items` and
the relic reward catalog from the upstream `master` branch of `data/json/Relics.json` in the
[WFCD/warframe-items](https://github.com/WFCD/warframe-items) project. Item artwork resolves to
`raw.githubusercontent.com/WFCD/warframe-items` as the player views it. Both catalogs are
validated on load and kept in a local cache, and the cache records the retrieval time and a
content hash. The item catalog supplies canonical item names, `/Lotus/` identifiers, categories,
mastery metadata, image names, and Prime-component context. It is data consumed at runtime, not
vendored application source.

The relic catalog data is published under the MIT License (Copyright 2017 Kaptard). Downstream
distributors should retain that license and copyright notice when redistributing a catalog copy or
a bundle that includes one.

Warframe names, artwork, and game data are associated with Digital Extremes. This project is unofficial and does not claim ownership of them.

## Bundled currency icons

`app/src/assets/platinum.png` and `app/src/assets/ducats.png` are Digital Extremes' own in-game icons for Platinum and Orokin Ducats, and `app/src/MetalMark.tsx` is the component that draws them. They are bundled rather than fetched because they label which currency a figure is quoted in, and that must not depend on the network.

They are used unaltered in form, for identification of the currency they depict, in a tool that reads prices in those currencies. Digital Extremes retains all rights in them; they are not covered by this project's GPL-3.0-only license and are not the project's to relicense. A distributor that cannot carry third-party game art should replace or remove them: nothing else in the interface depends on them, and every figure they mark is also named in text beside it.

## Rust and JavaScript dependencies

The application is built from third-party crates and npm packages under their respective licenses. `Cargo.lock` and `app/pnpm-lock.yaml` record the resolved dependency graph. The platform-facing ones are worth naming: [xcap](https://github.com/nashaofu/xcap) (Apache-2.0) for screen capture, `libwayshot-xcap` 0.3.3 (BSD-2-Clause) for direct wlroots capture, a renamed publication of [nashaofu/wayshot](https://github.com/nashaofu/wayshot), itself a fork of [waycrate/wayshot](https://github.com/waycrate/wayshot), [image](https://github.com/image-rs/image) (MIT OR Apache-2.0) for the crop pipeline, and [proc-maps](https://github.com/benfred/proc-maps) (MIT), [read-process-memory](https://github.com/luser/read-process-memory) (MIT) and [sysinfo](https://github.com/GuillaumeGomez/sysinfo) (MIT) for Windows process access. Each encapsulates its own platform `unsafe`, which is what lets every crate in this workspace but `win-capture` keep `#![forbid(unsafe_code)]`. Binary distributors are responsible for producing any dependency-license bundle required by their distribution.

The Linux capture backends add a platform stack worth naming, all of it GPL-3.0-compatible. The desktop-portal path uses [ashpd](https://github.com/bilelmoussaoui/ashpd) (MIT) for the `org.freedesktop.portal.ScreenCast` handshake and [pipewire](https://gitlab.freedesktop.org/pipewire/pipewire-rs) with `libspa` (both MIT) to read the granted stream; the KWin path uses [zbus](https://github.com/dbus2/zbus) (MIT) for `org.kde.KWin.ScreenShot2` and [rustix](https://github.com/bytecodealliance/rustix) (Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT) for the pipe it returns pixels over; the wlroots path uses [wayland-client](https://github.com/Smithay/wayland-rs) and `wayland-protocols` (both MIT) for the protocol probe and xdg-output geometry. These crates bind to the distribution's own PipeWire (MIT) and D-Bus libraries, which Linux packages depend on rather than bundle.

Windows desktop capture uses [windows-rs](https://github.com/microsoft/windows-rs) 0.62.2
(MIT OR Apache-2.0) for DXGI and Direct3D 11 bindings. The app's `win-capture` crate owns the
duplication session; xcap remains responsible for Windows window discovery, not pixel capture.

`keyring` 4.1.5 (MIT OR Apache-2.0) is called out individually: it is what stores the warframe.market credential in the platform's own secret store where one is available, and its license is GPL-3.0-compatible.
