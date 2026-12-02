# Cupertino desktop for KDE Plasma 6

A macOS-flavoured Plasma 6 desktop: a menubar panel (system menu, window title, tray) and
a floating dock with Launchpad, skinned consistently across Plasma, Qt/Kvantum, GTK,
window decorations, icons, cursors, wallpapers and the splash screen.

![Menubar and dock](docs/chrome.png)

The Launchpad widget that the dock opens is its own project:
**[cupertino-launchpad](https://github.com/AxDSan/cupertino-launchpad)** (vendored here as
`packages/plasma/plasmoids/org.cupertino.launchpad`, refreshed by
`scripts/sync-launchpad.sh`).

![Launchpad](docs/launchpad.png)

![A folder in the Launchpad](docs/folder.png)

## Quick start

```sh
git clone https://github.com/AxDSan/cupertino-desktop
cd cupertino-desktop

./scripts/install.sh          # theme packages + config files
./scripts/check.sh            # what is installed, and what is active
systemctl --user restart plasma-plasmashell.service
```

Then, only if you also want this exact panel arrangement (it **replaces** your panels and
desktop containment):

```sh
./scripts/install.sh --layout
systemctl --user restart plasma-plasmashell.service
```

Anything the installer overwrites is copied to `~/.config/cupertino-backup-<timestamp>/`
first. Log out and back in for the GTK and Kvantum side to take effect in running apps.

### Requirements

| Need | Fedora | Why |
|---|---|---|
| Kvantum | `sudo dnf install kvantum` | the Qt/KDE widget style (`widgetStyle=kvantum`, style `Cupertino`) |
| Inter font | `sudo dnf install rsms-inter-fonts` | `kdeglobals` sets the UI font to Inter 10 |
| GTK 3/4 | already present on Plasma installs | GTK apps read `~/.config/gtk-{3,4}.0` |

## What is in here

### Theme packages (`packages/`, installed under `~/.local/share`)

| Package | Installs to | Styles |
|---|---|---|
| `plasma/look-and-feel/org.cupertino.{light,dark}.desktop` | `plasma/look-and-feel/` | splash screen + defaults for the global theme |
| `plasma/desktoptheme/Cupertino-{Light,Dark}` | `plasma/desktoptheme/` | Plasma widgets and panel |
| `plasma/plasmoids/org.cupertino.*` | `plasma/plasmoids/` | **System Menu**, **Spotlight**, **Control Center**, **Dock Separator**, **Launchpad** |
| `plasma/plasmoids/com.github.antroids.application-title-bar` | `plasma/plasmoids/` | the focused window's title in the menubar |
| `aurorae/Cupertino-{Light,Dark}` | `aurorae/themes/` | window decorations |
| `color-schemes/Cupertino{Light,Dark}.colors` | `color-schemes/` | colour scheme for Plasma, Qt and KDE apps |
| `icons/Cupertino`, `icons/Cupertino-Dark` | `icons/` | icon theme (falls back to Breeze/hicolor) |
| `icons/Cupertino-cursors` | `icons/` | mouse cursors |
| `wallpapers/Cupertino`, `wallpapers/CupertinoKit` | `wallpapers/` | desktop wallpapers |
| `kvantum/Cupertino`, `kvantum/CupertinoDark` | `~/.config/Kvantum/` | Kvantum widget styles |
| `gtk/Cupertino-{Light,Dark}` | `themes/` | GTK 3/4 app theme |

### Config files (`configs/`, installed under `~/.config`)

`kdeglobals` (colour scheme, icon theme, font, widget style), `plasmarc` (Plasma style),
`kwinrc` (decorations), `ksplashrc`, `kscreenlockerrc`, `breezerc`, `gtk-3.0/`,
`gtk-4.0/` (GTK theme, icon theme, cursor and font, plus the window-control CSS) and
`Kvantum/kvantum.kvconfig`.

Paths inside these files are stored as `__HOME__` and rewritten to your home directory by
`install.sh`, so the same files work for any user.

### Panel layout (`layout/plasmoids-appletsrc`)

The panels, the applets in them and their settings — menubar on top, dock at the bottom,
35 applets in total. It is sanitised: the Launchpad's folder list and the desktop
containment's own contents (icon positions, wallpaper slideshow, activity mapping) are
cleared, and `activityId` is emptied so the layout binds to your default activity.

Replacing `plasma-org.kde.plasma.desktop-appletsrc` discards your current panels and
desktop widgets — that is what `--layout` is for, and the file is backed up first.

## Switching between light and dark

Every piece exists as Light and Dark. Either use System Settings
(Colours, Plasma Style, Window Decorations, Icons) or:

```sh
# dark
kwriteconfig6 --file kdeglobals --group General --key ColorScheme CupertinoDark
kwriteconfig6 --file plasmarc   --group Theme   --key name Cupertino-Dark
kwriteconfig6 --file kwinrc     --group org.kde.kdecoration2 --key theme __aurorae__svg__Cupertino-Dark
kwriteconfig6 --file ksplashrc  --group KSplash --key Theme org.cupertino.dark.desktop
qdbus6 org.kde.KWin /KWin reconfigure
systemctl --user restart plasma-plasmashell.service
```

## Credits and licensing

The theme components are not all the same licence — see [`CREDITS.md`](CREDITS.md) for the
author and declared licence of each one. The repository as a whole is GPL-3.0-or-later
([`LICENSE`](LICENSE)).
