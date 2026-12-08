<p align="center">
  <img src="images/hx-edit-unbound-icon.png" alt="HX Edit Unbound" width="96">
</p>

<h1 align="center">Line 6 HX Edit Unbound &mdash; Windows &amp; macOS Installers</h1>

<p align="center">
  Installers, scripts, full source code, companion tools, and bilingual documentation (EN / FR) for <b>Windows</b> and <b>macOS</b> in two separate folders.
</p>

<p align="center">
  <img src="images/picker-showcase.png" alt="HX Edit Unbound Workbench with NAM captures" width="900">
</p>

---

## Repository Structure

| Folder | Platform | Main Contents |
|---|---|---|
| [`windows/`](windows/) | **Windows 10 / 11 (64-bit)** | Inno Setup script (`HX-Edit-Unbound.iss`), 7-Zip packager (`build-installer.ps1`), setup/launcher scripts (`setup.ps1`, `start.ps1`, `demo-workbench.ps1`, `install-nam-training.ps1`, `installer.cmd`, `uninstall.cmd`), C# launcher (`HX-Edit-Unbound.exe`), full `src/`, `helix-lt-nam/` &amp; `hx-unbound-floor/` tools, PDF manuals (EN &amp; FR). |
| [`macos/`](macos/) | **macOS (Intel &amp; Apple Silicon)** | Standalone macOS installer (`Installer HX Edit Unbound.command`), Bash installer/launchers (`setup-macos.sh`, `start-macos.sh`, `demo-workbench-macos.sh`, `install-nam-training-macos.sh`, `uninstall-macos.sh`, `build-macos-dmg.sh`), ZIP packager (`build-installer-mac.ps1`), full macOS-ready `src/`, companion tools, macOS PDF manuals (EN &amp; FR). |
| [`images/`](images/) | **Gallery / Assets** | All application screenshots and icon assets used in documentation and this page (`36` screenshots + app icon). |

> **Where to download prebuilt installers (`.exe` / `.zip` / `.dmg` / `.pkg`)?**  
> GitHub rejects Git commits containing files larger than 100 MB (and warns above 50 MB). Compiled installer binaries (`HX-Edit-Unbound-Setup-Inno.exe`, `HX-Edit-Unbound-Setup.zip`, `HX-Edit-Unbound-Setup-macOS.zip`) belong in the **Releases** tab of this repository, or can be rebuilt locally from [`windows/`](windows/) and [`macos/`](macos/).

---

## Feature Showcase

| Workbench Overview | Four Layouts: Workbench |
|---|---|
| ![Workbench Overview](images/workbench-labeled.png) | ![Workbench Layout](images/layout-workbench.png) |

| Classic+ | Rig on Stage |
|---|---|
| ![Classic+](images/layout-classic-plus.png) | ![Rig on Stage](images/layout-stage.jpg) |

| Focus Mode | NAM Capture Library |
|---|---|
| ![Focus Mode](images/focus-mode.jpg) | ![NAM Library](images/library.png) |

| Built-in TONE3000 Browser | Level Presets &amp; Art Packs |
|---|---|
| ![TONE3000](images/tone3000.png) | ![Level Presets](images/levels.png) |

---

## Quick Start

### 1. Windows (`windows/`)
1. Install official **Line 6 HX Edit 3.82** and **Python 3.10+ (64-bit)**.
2. Run the compiled installer from **Releases** (`HX-Edit-Unbound-Setup-Inno.exe`), or set up directly from [`windows/`](windows/) in PowerShell:
   ```powershell
   cd windows
   .\setup.ps1
   .\start.ps1
   ```
3. Manuals:
   * English: [`windows/docs/HX-Edit-Unbound-Manual-EN.pdf`](windows/docs/HX-Edit-Unbound-Manual-EN.pdf)
   * French (FR): [`windows/docs/HX-Edit-Unbound-Manual-FR.pdf`](windows/docs/HX-Edit-Unbound-Manual-FR.pdf)

### 2. macOS (`macos/`) &mdash; Experimental / Partial Compatibility
1. Install official **Line 6 HX Edit 3.82** (`/Applications/Line6/HX Edit.app`) and **Python 3.10+**.
2. Extract the macOS setup archive from **Releases** (or copy [`macos/`](macos/)), then **Right-click &rarr; Open** `Installer HX Edit Unbound.command`, or run in Terminal:
   ```bash
   cd macos
   bash macos/setup-macos.sh
   ```
3. See [`macos/README-MACOS.md`](macos/README-MACOS.md) and the macOS compatibility manuals before installing (offline Workbench works on all Intel &amp; Apple Silicon Macs; Frida `HX Edit NAM` mode targets Apple Silicon only; C#/WebView2 overlays remain Windows-only):
   * English: [`macos/docs/HX-Edit-Unbound-Manual-macOS-EN.pdf`](macos/docs/HX-Edit-Unbound-Manual-macOS-EN.pdf)
   * French (FR): [`macos/docs/HX-Edit-Unbound-Manual-macOS-FR.pdf`](macos/docs/HX-Edit-Unbound-Manual-macOS-FR.pdf)

---

## Credits &amp; Legal Notices

* Built upon **HX Edit Unbound** (`Suddl3/hx-edit-unbound`), **HX Unbound Floor** (`savedadodo` / `Suddl3/hx-unbound-floor`), **hx-stomp-nam-lite** (`nocaseguy`), and the converter/port by Andrei Eronin (`andreidevs/helix-lt-nam`, `andreidevs/hx-edit-nam`).
* **Line 6, Helix, and HX Edit** are trademarks of Yamaha Guitar Group. No proprietary Line 6 installers, firmware files, or personal API keys are distributed in this repository.
