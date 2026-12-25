#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
source ./mime-common.sh
[[ $EUID != 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
config=${XDG_CONFIG_HOME:-$HOME/.config}/nautilus-m365
apps=${XDG_DATA_HOME:-$HOME/.local/share}/applications
[[ -f "$config/previous-defaults" ]] || { echo 'No installation record found.'; exit 1; }
# Only restore defaults that still point to this project.
while IFS=$'\t' read -r mime previous; do
    current=$(get_default "$mime")
    case "$current" in
        nautilus-m365-word.desktop|nautilus-m365-excel.desktop|nautilus-m365-powerpoint.desktop)
            if [[ -n "$previous" ]]; then
                if ! set_default "$mime" "$previous"; then
                    echo "ERROR: Could not restore $mime to $previous; installation record retained." >&2
                    exit 1
                fi
                echo "Restored: $mime -> $previous"
            else
                echo "No previous default for $mime; desktop will choose a fallback."
            fi ;;
    esac
done < "$config/previous-defaults"
rm -f "$apps"/nautilus-m365-{word,excel,powerpoint}.desktop "$HOME/.local/bin/nautilus-m365-open"
# Remove only our desktop IDs from user MIME lists, preserving other entries.
/usr/bin/python3 - "$apps" <<'PY'
import os, pathlib, sys
ids = {'nautilus-m365-'+x+'.desktop' for x in ('word','excel','powerpoint')}
for p in (pathlib.Path(os.environ.get('XDG_CONFIG_HOME') or pathlib.Path.home()/'.config')/'mimeapps.list', pathlib.Path(sys.argv[1])/'mimeapps.list'):
    if not p.is_file(): continue
    lines=[]
    for line in p.read_text().splitlines(keepends=True):
        if '=' in line and not line.lstrip().startswith(('#',';')):
            key, val=line.rstrip('\n').split('=',1)
            parts=val.split(';')
            if ids.intersection(parts):
                remaining=[v for v in parts if v and v not in ids]
                if remaining: lines.append(key+'='+';'.join(remaining)+';\n')
                continue
        lines.append(line)
    p.write_text(''.join(lines))
PY
update-desktop-database "$apps"
while IFS=$'\t' read -r mime previous; do
    current=$(get_default "$mime")
    echo "Final: $mime -> ${current:-none}"
    case "$current" in nautilus-m365-*.desktop) echo "ERROR: stale default; record retained." >&2; exit 1;; esac
done < "$config/previous-defaults"
rm -f "$config/previous-defaults" "$config/edge-profile"
echo 'Removed. Existing unrelated handlers were retained.'
