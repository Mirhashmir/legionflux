#!/usr/bin/env bash
# Build a native Ubuntu/Debian package from an activated Python virtual environment.
set -euo pipefail

cd "$(dirname "$0")/.."
project="$PWD"
version="$(python -c 'from config.settings import APP_VERSION; print(APP_VERSION)')"
arch="$(dpkg --print-architecture)"
name="legionflux"
output="$project/dist/${name}_${version}_${arch}.deb"

mkdir -p build dist
python -m PyInstaller \
    --noconfirm --clean --onedir --name "$name" \
    --specpath "$project/build" \
    --workpath "$project/build/pyinstaller" \
    --distpath "$project/dist" \
    --add-data "$project/ui:ui" \
    --add-data "$project/assets:assets" \
    --hidden-import config.settings \
    --hidden-import app.setting.manager \
    --hidden-import app.profile.manager \
    --hidden-import app.keyboard.manager \
    --hidden-import PyQt6.QtQuick \
    --hidden-import PyQt6.QtSvg \
    --collect-submodules usb.backend \
    "$project/main.py"

stage="$(mktemp -d "$project/build/deb.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
chmod 0755 "$stage"
install -d "$stage/DEBIAN" "$stage/opt" "$stage/usr/bin" \
    "$stage/usr/share/applications" \
    "$stage/usr/share/icons/hicolor/scalable/apps" \
    "$stage/usr/lib/udev/rules.d"

cp -a "$project/dist/$name" "$stage/opt/$name"
ln -s "/opt/$name/$name" "$stage/usr/bin/$name"
install -m 0644 packaging/legionflux.desktop "$stage/usr/share/applications/"
install -m 0644 assets/images/logo.svg "$stage/usr/share/icons/hicolor/scalable/apps/legionflux.svg"
install -m 0644 packaging/60-legionflux.rules "$stage/usr/lib/udev/rules.d/"

# Include project and upstream notices in the installed documentation.
docs="$stage/usr/share/doc/$name"
install -d "$docs/licenses"
install -m 0644 LICENSE "$docs/copyright"
install -m 0644 LICENSE README.md THIRD_PARTY_NOTICES.md "$docs/"
cp -a licenses/. "$docs/licenses/"

# Record the actual build versions and retain license files shipped by the wheels.
python - "$docs" <<'PY'
from importlib.metadata import distribution
from pathlib import Path
import platform
import shutil
import sys

docs = Path(sys.argv[1])
versions = [f"Python: {platform.python_version()}", f"Architecture: {platform.machine()}", f"libc: {' '.join(platform.libc_ver())}"]
for name in ("PyQt6", "PyQt6-Qt6", "PyQt6-sip", "qasync", "pyusb", "pyinstaller"):
    package = distribution(name)
    versions.append(f"{name}: {package.version}")
    for entry in package.files or ():
        if entry.name.upper().startswith(("LICENSE", "COPYING", "NOTICE", "COPYRIGHT")) or "licenses" in entry.parts:
            source = Path(package.locate_file(entry))
            if source.is_file() and not entry.is_absolute() and ".." not in entry.parts:
                destination = docs / "licenses" / name / entry
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source, destination)
(docs / "build-info.txt").write_text("\n".join(versions) + "\n", encoding="utf-8")
PY


cat > "$stage/DEBIAN/control" <<EOF
Package: legionflux
Version: $version
Section: utils
Priority: optional
Architecture: $arch
Maintainer: Mirhashmi <mirhashmi.ir@gmail.com>
Depends: udev, libusb-1.0-0, libgl1, libegl1, libdbus-1-3, libfontconfig1, libxkbcommon0, libxkbcommon-x11-0, libx11-xcb1, libxcb-cursor0, libxcb-icccm4, libxcb-image0, libxcb-keysyms1, libxcb-randr0, libxcb-render-util0, libxcb-shape0, libxcb-xfixes0, libxcb-xkb1, libxcb-sync1, libxcb-shm0, libxcb-util1, libxcb1, libglib2.0-0t64 | libglib2.0-0
Description: Four-zone RGB keyboard controller for supported Lenovo laptops
 Manage lighting profiles, effects and keyboard shortcuts from the desktop.
EOF

# Reload only USB rules; unavailable udev in a container must not fail installation.
cat > "$stage/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = configure ] && command -v udevadm >/dev/null 2>&1; then
    udevadm control --reload-rules || true
    udevadm trigger --subsystem-match=usb --attr-match=idVendor=048d || true
fi
EOF
cat > "$stage/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = remove ] || [ "$1" = purge ]; then
    if command -v udevadm >/dev/null 2>&1; then
        udevadm control --reload-rules || true
    fi
fi
EOF
chmod 0755 "$stage/DEBIAN/postinst" "$stage/DEBIAN/postrm"

dpkg-deb --root-owner-group --build "$stage" "$output"
dpkg-deb --info "$output"
printf 'Package: %s\n' "$output"
