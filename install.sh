#!/usr/bin/env bash
# Install only this plugin's integration files. No sudo or package changes.
set -euo pipefail

PLUGIN_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
OMARCHY_CONFIG="${OMARCHY_CONFIG_DIR:-$HOME/.config/omarchy}"
APP_DIR="${EASYCLIPROXYAPI_DIR:-$HOME/.local/opt/EasyCLIProxyAPI}"

if [[ ! -x $APP_DIR/EasyCLIProxyAPI ]]; then
  echo "EasyCLIProxyAPI was not found at $APP_DIR/EasyCLIProxyAPI" >&2
  echo "Set EASYCLIPROXYAPI_DIR to its portable application directory." >&2
  exit 1
fi
command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
command -v inotifywait >/dev/null || { echo "inotify-tools (inotifywait) is required" >&2; exit 1; }

install -d "$OMARCHY_CONFIG/themed" "$OMARCHY_CONFIG/hooks/theme-set.d" "$OMARCHY_CONFIG/lib" "$HOME/.config/autostart"
install -m 0644 "$PLUGIN_DIR/theme/easycliproxyapi.json.tpl" "$OMARCHY_CONFIG/themed/easycliproxyapi.json.tpl"
install -m 0644 "$PLUGIN_DIR/lib/sync.py" "$OMARCHY_CONFIG/lib/easycliproxyapi-omarchy-sync.py"
install -m 0644 "$PLUGIN_DIR/lib/watch.py" "$OMARCHY_CONFIG/lib/easycliproxyapi-omarchy-watch.py"
install -m 0755 "$PLUGIN_DIR/hooks/theme-set" "$OMARCHY_CONFIG/hooks/theme-set.d/easycliproxyapi-omarchy-sync"
install -m 0644 "$PLUGIN_DIR/easycliproxyapi-omarchy-sync.desktop" "$HOME/.config/autostart/easycliproxyapi-omarchy-sync.desktop"

# Generate the current palette through Omarchy itself. This also runs the hook.
omarchy theme refresh

# Start one watcher now; its nonblocking lock prevents duplicate instances.
if ! pgrep -f '^python3 .*/easycliproxyapi-omarchy-watch.py$' >/dev/null; then
  nohup python3 "$OMARCHY_CONFIG/lib/easycliproxyapi-omarchy-watch.py" \
    >"${XDG_STATE_HOME:-$HOME/.local/state}/easycliproxyapi-omarchy-watch.log" 2>&1 </dev/null &
fi

# Select only the custom theme. Preserve the other appearance's remembered ID.
python3 - "$APP_DIR" <<'PY'
import json
import os
from pathlib import Path
import sys
import tempfile

app = Path(sys.argv[1])
manifest = json.loads((app / "themes/omarchy-current/theme.json").read_text(encoding="utf-8"))
assert manifest["id"] == "omarchy-current"
assert manifest["appearance"] in {"light", "dark"}
path = app / "theme-selection.json"
selection = {"version": 1, "selectedId": "omarchy-current", "lastLightId": "warm-sand-light", "lastDarkId": "midnight-dark"}
if path.exists():
    selection.update(json.loads(path.read_text(encoding="utf-8")))
selection["selectedId"] = "omarchy-current"
selection["lastLightId" if manifest["appearance"] == "light" else "lastDarkId"] = "omarchy-current"
fd, temporary = tempfile.mkstemp(prefix=".theme-selection-", dir=app)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        json.dump(selection, stream, separators=(",", ":"))
        stream.write("\n")
    os.replace(temporary, path)
except BaseException:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise
PY

echo "EasyCLIProxyAPI: Omarchy Current is selected. Use Reload in its theme selector."
