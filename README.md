<p align="center">
  <img src="icon.png" width="128" height="128" alt="FXBar Icon">
</p>

<h1 align="center">FXBar</h1>

<p align="center">
  <strong>A lightweight macOS menu bar app for instant currency conversion.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B-blue?style=flat-square" alt="macOS 14+">
  <img src="https://img.shields.io/badge/swift-5.9-orange?style=flat-square" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT License">
</p>

---

FXBar lives in your menu bar and gives you real-time currency conversion in a single click. No dock icon, no clutter — just fast, accurate exchange rates when you need them.

## Features

- **Menu Bar Native** — lives in the macOS menu bar, no dock icon
- **Real-time Conversion** — rates update as you type
- **Bidirectional** — type in either field, the other updates instantly
- **150+ Currencies** — powered by the [Frankfurter API](https://frankfurter.dev) (ECB data, no API key needed)
- **Swap Button** — flip currencies with one click
- **Offline Support** — cached rates persist across restarts
- **Spotlight & Shortcuts** — "Convert currency in FXBar" via Spotlight
- **Global Hotkey** — press `⌘⇧X` from anywhere to toggle FXBar
- **Launch at Login** — start automatically when you log in
- **CZK Pinned** — Czech Koruna, EUR, USD, GBP always at the top

## Install

### Quick Install

```bash
git clone <repo-url> && cd FXBar
./install.sh
```

This builds a Release version and copies `FXBar.app` to `/Applications`.

### From Xcode

```bash
open FXBar.xcodeproj
```

Press `⌘R` to build and run. The app appears as a `$↻` icon in the menu bar.

## Usage

| Action | How |
|---|---|
| Open / Close | Click the menu bar icon or press **⌘⇧X** |
| Convert | Type an amount — the other field updates in real-time |
| Swap currencies | Click the **↕** swap button between the fields |
| Change currency | Click the currency dropdown (CZK, EUR, USD, GBP pinned at top) |
| Refresh rates | Click the **↻** button in the rate info bar |
| Settings | Click the **⚙** gear icon in the header |
| Spotlight | "Convert currency in FXBar" or use the Shortcuts app |
| Quit | Settings → Quit FXBar, or right-click the menu bar icon |

## Settings

- **Launch at Login** — auto-start FXBar when you log in
- **Keyboard Shortcut** — toggle the `⌘⇧X` global hotkey on/off
- **Refresh Interval** — 15 min · 30 min · 1 hr · 2 hr

## Requirements

- macOS 14.0+
- Xcode 15+ (for building from source)

## Uninstall

```bash
rm -rf /Applications/FXBar.app
```

## License

MIT
