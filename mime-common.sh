# Shared GNOME MIME helpers. Source from Bash.
get_default() {
    /usr/bin/python3 - "$1" <<'PY'
import sys
from gi.repository import Gio
app = Gio.AppInfo.get_default_for_type(sys.argv[1], False)
print(app.get_id() or '' if app else '')
PY
}
set_default() {
    gio mime "$1" "$2" >/dev/null && [[ "$(get_default "$1")" == "$2" ]]
}
