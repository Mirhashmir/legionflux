<p align="center">
  <img src="assets/readme/logo.svg" alt="LegionFlux Logo" width="120">
</p>

<h1 align="center">LegionFlux</h1>

<p align="center">
  A lightweight Linux desktop application for four-zone RGB keyboards on supported Lenovo laptops.
</p>

<p align="center">
  <img src="https://img.shields.io/github/v/release/Mirhashmir/legionflux?include_prereleases" alt="Release">
  <img src="https://img.shields.io/github/license/Mirhashmir/legionflux" alt="License">
  <img src="https://img.shields.io/badge/Platform-Linux-blue" alt="Linux">
  <img src="https://img.shields.io/badge/UI-PyQt6%20%2F%20QML-green" alt="PyQt6">
  <img src="https://img.shields.io/github/downloads/Mirhashmir/legionflux/total" alt="Downloads">
</p>

<p align="center">
  <a href="https://github.com/Mirhashmir/legionflux/releases">Download</a> ·
  <a href="#features">Features</a> ·
  <a href="#installation">Installation</a> ·
  <a href="https://github.com/Mirhashmir/legionflux/issues">Report an issue</a>
</p>

> **Release status:** In development. The installed application has been tested on one IdeaPad Gaming 3 configuration; other hardware has not yet been verified.

## Screenshots

<p align="center">
  <img src="assets/readme/profile-page.png" width="23%" alt="Profiles">
  <img src="assets/readme/editor-page.png" width="23%" alt="Profile Editor">
  <img src="assets/readme/setting-page.png" width="23%" alt="Settings">
  <img src="assets/readme/info-page.png" width="23%" alt="About">
</p>

<h3 align="center">System Tray</h3>

<p align="center">
  <img src="assets/readme/windows-tray.png" width="280" alt="System Tray">
</p>

## Features

- Create, edit, duplicate, reorder and select RGB lighting profiles.
- Set independent colors for four keyboard zones.
- Static, Breath, Wave and Hue lighting effects.
- Adjustable brightness, animation speed and Wave direction.
- Automatically detect known USB RGB controllers.
- Cycle saved profiles with Fn+Space on compatible hardware.
- Switch profiles from the system tray.
- Light and dark themes, autostart and start minimized.
- Run without root after the appropriate udev permissions are configured.

## Hardware compatibility

LegionFlux targets four-zone RGB controllers with USB vendor ID `048d`. It does not target per-key RGB keyboards or white-only backlights.

| Model year | Device family | USB product ID |
| --- | --- | --- |
| 2024 | Legion Pro | `c995` |
| 2024 | Legion Regular / Slim | `c994` |
| 2024 | Lenovo LOQ | `c993` |
| 2023 | Legion Pro | `c985` |
| 2023 | Legion Slim | `c984` |
| 2023 | Lenovo LOQ | `c983` |
| 2022 | Legion Pro / Regular | `c975` |
| 2022 | IdeaPad Gaming | `c973` |
| 2021 | Legion Pro / Regular | `c965` |
| 2021 | IdeaPad Gaming | `c963` |
| 2020 | Legion Pro / Regular | `c955` |

The controller list is based on [LegionAura](https://github.com/Nivedck/LegionAura). Detection support is not a guarantee of full compatibility.

**Tested hardware:** Lenovo IdeaPad Gaming 3 15IAH7 (82S9), USB ID `048d:c973`, Ubuntu 26.04 (64-bit). Installation and operation after reboot have been confirmed on this system. Other controllers, firmware versions and distributions require hardware testing.

Check your USB controller:

```bash
lsusb -d 048d:
```

## Installation

When a Debian package is available, download the matching `.deb` file from the project's Releases page and install it:

```bash
sudo apt install ./legionflux_1.0.0_amd64.deb
```

Launch **LegionFlux** from the applications menu or run:

```bash
legionflux
```

The package installs USB access rules. If access is not granted immediately, log out and back in or reboot. Do not run the application with sudo. Close other RGB controller applications before starting LegionFlux.

## Usage

Create a profile, select a lighting effect, configure its available options and save it. Select a profile to apply it to the keyboard. On supported firmware, Fn+Space cycles through saved profiles.

Wave and Hue generate their own colors; Static and Breath use the four selected zone colors.

Settings and profiles are stored in `~/.config/legionflux/storage/`.

## Development

Use a Linux system with Python 3.10 or newer (subject to the pinned wheel requirements), a compatible Qt runtime and libusb.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirement.txt
```

Install the USB access rules for source runs if they are not already installed:

```bash
sudo install -m 0644 packaging/60-legionflux.rules /etc/udev/rules.d/60-legionflux.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=usb --attr-match=idVendor=048d
```

Then launch without elevated privileges:

```bash
python main.py
```

## Build a Debian package

On an appropriate Ubuntu/Debian build host, activate the environment above and install PyInstaller.

```bash
python -m pip install pyinstaller
bash packaging/build-deb.sh
```

The package is created in `dist/`. The `.deb` contains the application and bundled runtime dependencies; the adjacent PyInstaller directory and `build/` are not required for installation. System libraries declared by the package are installed by apt.

Linux binary compatibility depends on the build environment, including glibc and the Qt wheels. Builds are not guaranteed to work on older distributions.

Before distributing a binary, follow the release compliance checklist in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Inspect the generated package before publication:

```bash
dpkg-deb --info dist/legionflux_1.0.0_amd64.deb
dpkg-deb --contents dist/legionflux_1.0.0_amd64.deb
sha256sum dist/legionflux_1.0.0_amd64.deb
```

Verify the installed documentation under `/usr/share/doc/legionflux/`, including the license notices and `build-info.txt`. The package inspection is not a substitute for an actual installation and hardware test.

## Uninstall

```bash
sudo apt remove legionflux
```

User profiles and preferences remain in the home directory. Disable autostart before uninstalling if it was enabled.

## Project structure

```text
app/        Application managers, models and helpers
assets/     Icons and logo
config/     Application configuration
core/       Reusable application framework
packaging/  Debian packaging and USB permissions
ui/         QML windows, pages and components
utils/      Independent USB and autostart utilities
```

## License

LegionFlux is licensed under the GNU General Public License, version 3 only (GPL-3.0-only). See [LICENSE](LICENSE).

Third-party components retain their own licenses. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Acknowledgements

Developed by **Mirhashmi**.

Thanks to [Nivedck and LegionAura](https://github.com/Nivedck/LegionAura) for the USB protocol reference and supported controller list, and to the open-source Python, Qt and icon communities.

LegionFlux is an independent community project and is not affiliated with or endorsed by Lenovo.
