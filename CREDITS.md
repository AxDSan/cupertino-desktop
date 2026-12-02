# Credits

Each component keeps the licence its own metadata declares. Where a component declares no
licence, that is stated — check before redistributing or reusing it elsewhere.

| Component | Author (as declared) | Licence (as declared) |
|---|---|---|
| `plasma/look-and-feel/org.cupertino.{light,dark}.desktop` | Cupertino | GPL-3.0-or-later |
| `plasma/desktoptheme/Cupertino-{Light,Dark}` | Cupertino | GPL-3.0-or-later |
| `plasma/plasmoids/org.cupertino.{applemenu,spotlight,controlcenter,docksep}` | Cupertino | GPL-2.0-or-later |
| `plasma/plasmoids/org.cupertino.launchpad` | Cupertino (fork: see below) | GPL-2.0-or-later |
| `plasma/plasmoids/com.github.antroids.application-title-bar` | Anton Kharuzhy | GPL-3.0+ |
| `aurorae/Cupertino-{Light,Dark}` | Cupertino | not declared |
| `color-schemes/Cupertino{Light,Dark}.colors` | Cupertino | not declared |
| `icons/Cupertino`, `icons/Cupertino-Dark` | Cupertino ("original artwork") | not declared in `index.theme` |
| `icons/Cupertino-cursors` | Cupertino | not declared |
| `wallpapers/Cupertino`, `wallpapers/CupertinoKit` | Cupertino | metadata says **Custom** |
| `kvantum/Cupertino`, `kvantum/CupertinoDark` | Cupertino | not declared |
| `gtk/Cupertino-{Light,Dark}` | Cupertino | not declared |
| `configs/`, `layout/`, `scripts/` | this repository | GPL-3.0-or-later |

## Launchpad

`packages/plasma/plasmoids/org.cupertino.launchpad` is the fork maintained in
[AxDSan/cupertino-launchpad](https://github.com/AxDSan/cupertino-launchpad): folder
support, free arranging, drag handling, the folder animation and the performance work are
changes on top of upstream `org.cupertino.launchpad` 2.1. That repository keeps the
pristine upstream file for diffing.

## Third-party pieces this setup expects, but does not ship

- **Kvantum** (widget style engine) — GPL-3.0.
- **Inter** (UI font) — SIL OFL 1.1, packaged as `rsms-inter-fonts`.
