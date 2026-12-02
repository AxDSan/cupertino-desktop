#!/bin/sh
# Install the Cupertino desktop theme for the current user.
#
#   install.sh              install theme packages + configs (default)
#   install.sh --packages   theme packages only
#   install.sh --configs    config files only
#   install.sh --layout     also replace the panel/desktop layout
#   install.sh --all        packages + configs + layout
#
# Existing config files are backed up to ~/.config/cupertino-backup-<timestamp>/.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
data="${XDG_DATA_HOME:-$HOME/.local/share}"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
stamp=$(date +%Y%m%d-%H%M%S)
backup="$config/cupertino-backup-$stamp"

usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }

do_packages=1; do_configs=1; do_layout=0
for arg in "$@"; do
    case "$arg" in
        --packages) do_packages=1; do_configs=0; do_layout=0 ;;
        --configs)  do_packages=0; do_configs=1; do_layout=0 ;;
        --layout)   do_packages=0; do_configs=0; do_layout=1 ;;
        --all)      do_packages=1; do_configs=1; do_layout=1 ;;
        -h|--help)  usage; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

say() { printf '  %-58s %s\n' "$1" "$2"; }

install_tree() {                       # install_tree <src dir> <dest parent>
    name=$(basename "$1")
    dest="$2/$name"
    if [ -e "$dest" ]; then
        mkdir -p "$backup/$(dirname "$2")"
        cp -a "$dest" "$backup/$2/" 2>/dev/null || true
    fi
    mkdir -p "$2"
    rm -rf "$dest"
    cp -R "$1" "$dest"
    say "${dest#$HOME/}" "installed"
}

if [ "$do_packages" -eq 1 ]; then
    echo "Theme packages"
    for cat in "$here"/packages/plasma/*/; do
        for item in "$cat"*/; do install_tree "$item" "$data/plasma/$(basename "$cat")"; done
    done
    for item in "$here"/packages/aurorae/*/; do install_tree "$item" "$data/aurorae/themes"; done
    for item in "$here"/packages/color-schemes/*; do mkdir -p "$data/color-schemes"; cp -f "$item" "$data/color-schemes/"; done
    say "${data#$HOME/}/color-schemes" "2 colour schemes"
    for item in "$here"/packages/icons/*/; do install_tree "$item" "$data/icons"; done
    for item in "$here"/packages/wallpapers/*/; do install_tree "$item" "$data/wallpapers"; done
    for item in "$here"/packages/kvantum/*/; do install_tree "$item" "$config/Kvantum"; done
    for item in "$here"/packages/gtk/*/; do install_tree "$item" "$data/themes"; done
fi

install_config() {                     # install_config <file> <dest path>
    [ -f "$1" ] || return 0
    if [ -f "$2" ]; then
        mkdir -p "$backup/$(dirname "${2#$config/}")"
        cp -a "$2" "$backup/${2#$config/}"
    fi
    mkdir -p "$(dirname "$2")"
    sed "s|__HOME__|$HOME|g" "$1" > "$2"
}

if [ "$do_configs" -eq 1 ]; then
    echo "Config files"
    for f in "$here"/configs/*; do
        [ -f "$f" ] || continue
        install_config "$f" "$config/$(basename "$f")"
        say "~/.config/$(basename "$f")" "written"
    done
    for dir in gtk-3.0 gtk-4.0 Kvantum; do
        [ -d "$here/configs/$dir" ] || continue
        for f in "$here/configs/$dir"/*; do
            [ -f "$f" ] || continue
            rel="$dir/$(basename "$f")"
            install_config "$f" "$config/$rel"
            say "~/.config/$rel" "written"
        done
    done
fi

if [ "$do_layout" -eq 1 ]; then
    echo "Panel layout (replaces panels and the desktop containment)"
    install_config "$here/layout/plasmoids-appletsrc" "$config/plasma-org.kde.plasma.desktop-appletsrc"
    say "~/.config/plasma-org.kde.plasma.desktop-appletsrc" "replaced"
fi

echo
[ "$do_configs" -eq 1 ] && echo "Log out and back in (or restart apps) for the GTK/Kvantum side to apply."
echo "Restart the shell:  systemctl --user restart plasma-plasmashell.service"
[ -d "$backup" ] && echo "Backups of anything replaced: $backup"
