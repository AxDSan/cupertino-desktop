#!/bin/sh
# Report what of the theme is installed and what is active.
set -u
data="${XDG_DATA_HOME:-$HOME/.local/share}"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
ok=0; missing=0
chk() { if [ -e "$2" ]; then printf '%-34s %s\n' "$1" "present"; ok=$((ok+1)); else printf '%-34s %s\n' "$1" "MISSING ($2)"; missing=$((missing+1)); fi; }

echo "Installed components"
chk "look-and-feel light/dark" "$data/plasma/look-and-feel/org.cupertino.light.desktop"
chk "plasma theme light"       "$data/plasma/desktoptheme/Cupertino-Light"
chk "plasmoids"                "$data/plasma/plasmoids/org.cupertino.applemenu"
chk "window decorations"       "$data/aurorae/themes/Cupertino-Light"
chk "colour schemes"           "$data/color-schemes/CupertinoLight.colors"
chk "icons"                    "$data/icons/Cupertino/index.theme"
chk "cursors"                  "$data/icons/Cupertino-cursors/index.theme"
chk "wallpapers"               "$data/wallpapers/CupertinoKit"
chk "Kvantum style"            "$config/Kvantum/Cupertino/Cupertino.kvconfig"
chk "GTK theme"                "$data/themes/Cupertino-Light"

echo
echo "Active settings"
[ -x "$(command -v kreadconfig6)" ] || { echo "kreadconfig6 not found"; exit 0; }
q() { printf '%-28s %s\n' "$2" "$(kreadconfig6 --file "$config/$1" --group "$3" --key "$4" 2>/dev/null)"; }
q kdeglobals ColorScheme      General ColorScheme
q kdeglobals Icons            Icons   Theme
q kdeglobals widgetStyle      KDE     widgetStyle
q kdeglobals font             General font
q plasmarc "Plasma theme" Theme name
q kwinrc    decorations       org.kde.kdecoration2 theme
q ksplashrc splash            KSplash Theme
q Kvantum/kvantum.kvconfig "Kvantum style" General theme

echo
echo "$ok present, $missing missing"
[ "$missing" -eq 0 ] || exit 1
