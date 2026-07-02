# NetSpeed

A minimal macOS menu bar app that displays live upload and download network speeds as text. No dropdown, no extra metrics — just the numbers.

## Preview

```
↓1.2M/s ↑240K/s
```

## Download

**[NetSpeed.zip — v1.0.0](https://github.com/surya-sanity/netspeed/releases/latest/download/NetSpeed.zip)**

1. Unzip and move `NetSpeed.app` to `/Applications`
2. Double-click to launch — speeds appear in the menu bar immediately

> First launch: if macOS blocks it, right-click → Open → Open

## Requirements

- macOS 13+
- Xcode Command Line Tools (`xcode-select --install`)

## Build & Run

```bash
git clone https://github.com/surya-sanity/netspeed.git
cd netspeed

swiftc -framework Cocoa main.swift -o NetSpeed
mkdir -p NetSpeed.app/Contents/MacOS
cp NetSpeed NetSpeed.app/Contents/MacOS/NetSpeed
cp Info.plist NetSpeed.app/Contents/Info.plist

open NetSpeed.app
```

## Rebuild after edits

```bash
swiftc -framework Cocoa main.swift -o NetSpeed
cp NetSpeed NetSpeed.app/Contents/MacOS/NetSpeed
pkill NetSpeed; open NetSpeed.app
```

## Quit

```bash
pkill NetSpeed
```

## How it works

Reads interface byte counters once per second via `getifaddrs` — a single syscall, no subprocesses. Skips loopback, AirDrop, and low-latency WLAN interfaces. Displays speeds using a monospaced digit font so the menu bar text doesn't shift as numbers change.

## License

MIT
