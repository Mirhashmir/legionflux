# Third-party notices

LegionFlux's original code is licensed under GPL-3.0-only. The following components and reference materials retain their respective upstream licenses. This inventory is a starting point for release compliance, not a complete audit of a built binary.

| Component | Version / role | License and upstream |
| --- | --- | --- |
| LegionAura | USB protocol and controller reference | [MIT](https://github.com/Nivedck/LegionAura/blob/main/LICENSE) |
| Iconify icon collections | Individual assets and authors listed below | Mixed licenses; see asset inventory |
| PyQt6 | 6.11.0 | [GPL-3.0-only](https://pypi.org/project/PyQt6/6.11.0/) |
| PyQt6-Qt6 / Qt | 6.11.1 | [LGPLv3 wheel; individual Qt components retain their licenses](https://pypi.org/project/PyQt6-Qt6/6.11.1/) |
| PyQt6-sip | 13.11.1 | [Upstream distribution and license metadata](https://pypi.org/project/PyQt6-sip/13.11.1/) |
| PyUSB | 1.2.1 | [BSD-3-Clause](https://github.com/pyusb/pyusb/blob/v1.2.1/LICENSE) |
| qasync | 0.28.0 (declared dependency) | [BSD-2-Clause](https://github.com/CabbageDevelopment/qasync/blob/v0.28.0/LICENSE) |
| PyInstaller | Build tool and bootloader; version depends on build environment | [GPL-2.0 with bootloader exception; some files Apache-2.0](https://pyinstaller.org/en/stable/license.html) |
| CPython | Bundled interpreter; version depends on build environment | [Python license and historical notices](https://docs.python.org/3/license.html) |

## Icon attribution and provenance

The developer confirms that the SVG icons were obtained through [Iconify](https://iconify.design/). Iconify aggregates independent collections; it is not a single license for all icons.

The following matches were established by comparing the actual SVG path data with [Iconify's collection data](https://github.com/iconify/icon-sets), including its [2025-11-29 snapshot](https://github.com/iconify/icon-sets/tree/47d268d155a51d13c5e50e37ca2bc76fb400d458/json) where current artwork has changed. SVG wrappers, sizing, transparent paths and animation removal may differ from the upstream export; local filenames were changed. No SVG files were modified during this audit.

| Local asset | Iconify identifier | Author | License |
| --- | --- | --- | --- |
| chevron-down.svg | [lucide:chevron-down](https://icon-sets.iconify.design/lucide/chevron-down/) | Lucide Contributors; Feather (Cole Bemis) | ISC / MIT |
| close.svg | [line-md:close](https://icon-sets.iconify.design/line-md/close/) | Vjacheslav Trushkin | MIT; animation removed in local SVG |
| copy.svg | [solar:copy-linear](https://icon-sets.iconify.design/solar/copy-linear/) | 480 Design | CC BY 4.0 |
| eye-off.svg | [tabler:eye-off](https://icon-sets.iconify.design/tabler/eye-off/) | Paweł Kuna | MIT |
| info.svg | [material-symbols:info-outline-rounded](https://icon-sets.iconify.design/material-symbols/info-outline-rounded/) | Google | Apache-2.0 |
| minimize.svg | [mynaui:minimize](https://icon-sets.iconify.design/mynaui/minimize/) | Praveen Juge | MIT |
| power.svg | [mingcute:power-fill](https://icon-sets.iconify.design/mingcute/power-fill/) | MingCute Design | Apache-2.0 |
| settings.svg | [material-symbols-light:settings-outline-rounded](https://icon-sets.iconify.design/material-symbols-light/settings-outline-rounded/) | Google | Apache-2.0 |
| trash.svg | [uil:trash](https://icon-sets.iconify.design/uil/trash/) | Iconscout / Design Barn Inc. | License discrepancy; see below |

Solar attribution: artwork by [480 Design](https://www.figma.com/community/file/1166831539721848736), distributed through Iconify under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The asset is provided in its local SVG representation with a different filename. Attribution does not imply endorsement.

Material Symbols and Material Symbols Light: [Google](https://github.com/google/material-design-icons), Apache-2.0. MingCute: [MingCute Design](https://github.com/mingcute-design/mingcute-icons), Apache-2.0. See the license texts below. These icons retain their respective licenses and are not relicensed as original LegionFlux code.

### Open provenance items

The following nine files have not been conclusively matched to an individual Iconify identifier: `arrow-down.svg`, `arrow-right.svg`, `arrow-up.svg`, `check.svg`, `edit.svg`, `eye.svg`, `keyboard.svg`, `pipette.svg`, and `plus.svg`. Several resemble Lucide or other collections, but resemblance alone is not sufficient evidence. Record the original Iconify identifiers and applicable licenses before publication.

Iconify's collection metadata labels Unicons Apache-2.0, but the [current upstream LICENSE](https://github.com/Iconscout/unicons/blob/master/LICENSE) contains the IconScout Simple License. The exact license applicable to the downloaded version of `uil:trash` remains unresolved. The current upstream notice is retained for reference; it is not a determination that the icon is cleared for redistribution. Confirm the applicable original terms before publication.

Confirm redistribution rights for the logo and any reused framework code as well. This inventory does not certify complete compliance.

## License texts

- [GNU GPL v3](LICENSE)
- [GNU LGPL v3](licenses/LGPL-3.0-only.txt)
- [LegionAura MIT](licenses/LegionAura.txt)
- [Lucide and Feather ISC/MIT](licenses/Lucide.txt)
- [Material Line Icons MIT](licenses/MaterialLineIcons.txt)
- [Tabler MIT](licenses/Tabler.txt)
- [Myna UI MIT](licenses/MynaUI.txt)
- [Apache License 2.0 (Material Symbols and MingCute)](licenses/Apache-2.0.txt)
- [Creative Commons Attribution 4.0 (Solar)](licenses/CC-BY-4.0.txt)
- [Unicons current upstream notice (license discrepancy unresolved)](licenses/Unicons-upstream.txt)
- [PyUSB BSD](licenses/PyUSB.txt)
- [qasync BSD](licenses/qasync.txt)

## Corresponding source and binary release checklist

Before publishing any Debian package:

1. Publish the exact LegionFlux source snapshot, including QML, assets, build scripts and notices, corresponding to the binary.
2. Record the actual interpreter, PyInstaller and dependency versions and build environment.
3. Inspect the actual PyInstaller output and retain the complete copyright and license notices for all bundled libraries, including Qt plugins, Qt third-party components, SIP, Python, the bootloader and any bundled native libraries. Wheel metadata alone may not be exhaustive.
4. Provide equivalent free access to complete corresponding source for the GPL/LGPL-covered bundled components (including any patches and necessary build information) alongside the binary release. Upstream links above identify components; they are not by themselves a guarantee of compliance. See the [GNU GPL FAQ](https://www.gnu.org/licenses/gpl-faq.html#HowCanIMakeSureEachDownloadGetsSource) and [Qt open-source obligations](https://www.qt.io/development/open-source-lgpl-obligations).
5. Preserve users' ability to replace or modify LGPL libraries, and document any necessary rebuild or installation instructions.
6. Verify the original source and redistribution rights of every icon, the logo and any reused framework code.
7. Rebuild the package with the final notices and test install, removal, autostart and hardware operation before publishing.

The initial hardware test covers the IdeaPad Gaming 3 15IAH7 only. Do not represent every detected controller as tested.
