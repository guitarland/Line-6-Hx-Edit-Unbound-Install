# HX Edit Unbound &mdash; Standalone macOS Installer

This folder is **100% standalone** and provides everything needed to install, run, package, and uninstall **HX Edit Unbound** on macOS.

## Contents

* `Installer HX Edit Unbound.command`: Double-clickable interactive macOS installer (English / French).
* `Desinstaller HX Edit Unbound.command`: Double-clickable macOS uninstaller (keeps `~/Library/Application Support/HX Edit NAM`).
* `macos/`: Core scripts (`setup-macos.sh`, `start-macos.sh`, `demo-workbench-macos.sh`, `install-nam-training-macos.sh`, `uninstall-macos.sh`, `build-macos-dmg.sh`).
* `docs/guide/HX-Edit-Unbound-Manual-macOS-EN.pdf`: Complete macOS manual in English (setup, usage, compatibility matrix &amp; limitations).
* `docs/guide/HX-Edit-Unbound-Manual-macOS-FR.pdf`: Complete macOS manual in French (FR).
* `build-installer-mac.ps1`: Windows PowerShell packager to build `dist\HX-Edit-Unbound-Setup-macOS.zip` (preserving `LF` endings and POSIX `0755` permissions).

## Installing on macOS

1. Extract `HX-Edit-Unbound-Setup-macOS.zip` on your Mac (or copy this folder over).
2. **Right-click &rarr; Open** on **`Installer HX Edit Unbound.command`** (or run `bash macos/setup-macos.sh` in Terminal).
3. Choose language (`Français` / `English`), Desktop alias preference, and optional modules (NAM Training engine, Art pack, TONE3000 Publishable Key).
4. Launch **`HX Edit Unbound.app`** from `~/Applications` (or Spotlight).

### Building a native `.dmg` and `.pkg` on Mac

On macOS (or via the root `.github/workflows/build-macos.yml` workflow on `macos-14`), run:

```bash
bash macos/build-macos-dmg.sh 1.1.0
```

This creates `HX-Edit-Unbound-Setup-1.1.0-macOS.pkg` and `HX-Edit-Unbound-Setup-1.1.0-macOS.dmg` in `dist/`.

## Compatibility on macOS

* **Offline Workbench (`--demo`, Intel &amp; Apple Silicon):** Works across all Macs with official **Line 6 HX Edit 3.82** installed in `/Applications/Line6/HX Edit.app`.
* **Patched USB `HX Edit NAM` mode (`src/start-hx-edit-nam-macos.py` &amp; `src/build-macos.py`):** **Apple Silicon (`arm64`) only**; injects Frida Gadget + WebKit TONE3000 into a local copy of `HX Edit.app`, including the **TONE3000 key** manager button (`tone_card.html` / `tone_side.html`) and `bash macos/start-macos.sh --tone-key` storing the publishable key in `~/Library/Application Support/HX Edit NAM/tone3000-publishable-key`.
* **Windows-only overlays:** C# WinForms / WebView2 (`NamLibrary.exe`, `FocusView.exe`, `start-hx-edit-nam.pyw`) only run on Windows.
