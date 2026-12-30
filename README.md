# QL Producer

Press Space on a sound in Finder and it opens like Quick Look: playing, with its waveform, key and tempo. Select a part and drag it straight into your DAW.

Needs macOS 14 or later, on Apple silicon or Intel.

## Install

Press **Command–Space** to open Spotlight, type **Terminal**, and press **Return**. In the Terminal window, paste the whole line below and press **Return**. It works from the default macOS zsh prompt.

```bash
curl -fsSL https://raw.githubusercontent.com/shreysaab15/ql-producer/main/install.sh | bash
```

It puts the app into Applications and opens it. Then macOS asks for one permission: click **Open System Settings** and switch on **QL Producer**. The app needs it to notice the Space key in Finder, and only you can give it. You do that once. Updates keep it.

The same line updates a copy you already have and deletes old ones.

### Without Terminal

1. **[Download QL Producer](https://github.com/shreysaab15/ql-producer/releases/latest/download/QL-Producer.dmg)**, open it and drag QL Producer onto Applications.
2. Open it. macOS blocks it the first time, because it isn't registered with Apple. Click **Done**, open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
3. Click **Set Up** and switch on **QL Producer** in the list that opens.

## Use an iPhone as the camera

Press **U** on any page or open **Control → Use iPhone** in the Orchestrator. Press **U** again to switch back. Lock the phone and stand it near your Mac with its rear cameras facing you. Use the same Apple Account with two-factor authentication and turn on Wi-Fi, Bluetooth and [Continuity Camera](https://support.apple.com/en-us/102546).

## Updates

From version 3.1 the app updates itself. It checks every 15 minutes and installs a new version while you're not using it. Your settings stay. To check now, click **••• → Check for Updates…** in its window.

Have an older one? Install once more as above. It replaces the one you have.

## What it sends

QL Producer checks this page for updates and requires the same signing certificate for each new version.

**Share Update Reports** is off by default. If you enable it in Settings, the app sends a random installation ID, version, build and update outcome to Cloudflare. The report store excludes IP addresses, names, files, audio and camera data. Cloudflare receives the source IP to route requests and limit abuse. Report records expire 30 days after their last report. Turning sharing off stops reports and discards the local ID. Automatic updates work with either setting.

This page has the finished app only. The source isn't public.
