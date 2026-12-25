#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
source ./mime-common.sh
profile=${1:-Default}
[[ $EUID != 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
config=${XDG_CONFIG_HOME:-$HOME/.config}/nautilus-m365
apps=${XDG_DATA_HOME:-$HOME/.local/share}/applications
bin=$HOME/.local/bin
for cmd in gio xdg-mime update-desktop-database zenity; do
    command -v "$cmd" >/dev/null || { echo "Missing: $cmd" >&2; exit 1; }
done
command -v microsoft-edge >/dev/null || command -v microsoft-edge-stable >/dev/null || { echo 'Install Edge first.' >&2; exit 1; }
/usr/bin/python3 -c 'from gi.repository import Gio' || { echo 'Install python3-gi.' >&2; exit 1; }
mkdir -p "$config" "$apps" "$bin"
# Refuse collisions with unrelated files; retain original defaults on reinstall.
if [[ ! -f "$config/previous-defaults" ]]; then
    for path in "$bin/nautilus-m365-open" "$apps"/nautilus-m365-{word,excel,powerpoint}.desktop; do
        [[ ! -e "$path" ]] || { echo "Existing file: $path" >&2; exit 1; }
    done
    for mime in application/vnd.openxmlformats-officedocument.{wordprocessingml.document,spreadsheetml.sheet,presentationml.presentation}; do
        printf '%s\t%s\n' "$mime" "$(get_default "$mime")"
    done > "$config/previous-defaults"
fi
printf '%s\n' "$profile" > "$config/edge-profile"
install -m 755 open-office-online "$bin/nautilus-m365-open"
for spec in 'word|Word|document|wordprocessingml.document' 'excel|Excel|spreadsheet|spreadsheetml.sheet' 'powerpoint|PowerPoint|presentation|presentationml.presentation'; do
    IFS='|' read -r key name icon suffix <<< "$spec"
    mime=application/vnd.openxmlformats-officedocument.$suffix
    cat > "$apps/nautilus-m365-$key.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Microsoft $name Online (OneDrive)
Exec="$bin/nautilus-m365-open" %u
Icon=x-office-$icon
Terminal=false
NoDisplay=true
MimeType=$mime;
DESKTOP
done
update-desktop-database "$apps"
for spec in 'word:wordprocessingml.document' 'excel:spreadsheetml.sheet' 'powerpoint:presentationml.presentation'; do
    mime="application/vnd.openxmlformats-officedocument.${spec#*:}"
    target="nautilus-m365-${spec%%:*}.desktop"
    if ! set_default "$mime" "$target"; then
        echo "ERROR: Failed to register $mime. Run uninstall.sh to roll back." >&2
        exit 1
    fi
    echo "OK: $mime -> $target"
    xdg=$(xdg-mime query default "$mime" || true)
    if [[ "$xdg" != "$target" ]]; then
        echo "Warning: xdg-mime reports '$xdg'; GIO verified '$target'." >&2
    fi
done
echo 'Installed. Test a OneDrive document in Nautilus.'
