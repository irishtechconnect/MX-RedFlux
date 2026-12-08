#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

bash -n "$ROOT/bin/mx-redflux"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/uninstall.sh"
bash -n "$ROOT/bin/mx-redflux-panel"
echo "Shell syntax checks passed."

python3 - "$ROOT/install.sh" <<'PY'
import re
import sys
from pathlib import Path

source = Path(sys.argv[1]).read_text(encoding="utf-8")
match = re.search(r"<<'CONF'\n(.*?)\nCONF", source, re.S)
assert match, "Installer must contain a default Redshift configuration block"
config = match.group(1)
assert not any(line.lstrip().startswith("#") for line in config.splitlines()), (
    "Redshift config must not contain hash comments; its INI parser uses semicolons"
)
assert "[redshift]" in config
assert "temp-day=2700" in config
assert "temp-night=1900" in config
assert "fade=1" in config
assert '"$BIN_DIR/mx-redflux" candle' in source, (
    "Installer must start the default preset immediately in graphical sessions"
)
assert "sed -i '/^[[:space:]]*#/d'" in source, (
    "Installer must migrate unsupported hash-comment lines from older generated configs"
)
assert "redshift.conf.before-hash-comment-fix" in source, (
    "Installer must back up the original config before migration"
)
assert 'legacy_autostart="$AUTOSTART_DIR/flux-candle.desktop"' in source, (
    "Installer must detect the old standalone f.lux autostart entry"
)
assert "flux-preset[[:space:]]+candle" in source, (
    "Installer must only retire the known legacy flux-preset Candle entry"
)
assert "flux-candle.desktop.legacy" in source, (
    "Installer must back up the legacy f.lux autostart before removing it"
)
assert 'rm -f "$legacy_autostart"' in source, (
    "Installer must remove the duplicate legacy autostart entry"
)
print("Default Redshift config, migration, and immediate-start checks passed.")
PY

"$ROOT/bin/mx-redflux" --help >/dev/null
if "$ROOT/bin/mx-redflux" definitely-not-a-preset >/dev/null 2>&1; then
  echo "Invalid preset unexpectedly succeeded." >&2
  exit 1
fi

python3 - "$ROOT/icons/mx-redflux.svg" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
assert root.tag == "{http://www.w3.org/2000/svg}svg", root.tag
print("SVG validation passed.")
PY

# Exercise the graphical-menu selection flow with stub YAD and Redshift commands.
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
mkdir -p "$TMP_DIR/stubs" "$TMP_DIR/home"

cat > "$TMP_DIR/stubs/yad" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$MXRF_CHOICE"
STUB

cat > "$TMP_DIR/stubs/pkill" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB

cat > "$TMP_DIR/stubs/notify-send" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB

cat > "$TMP_DIR/stubs/redshift-gtk" <<'STUB'
#!/usr/bin/env bash
printf 'redshift-gtk %s\n' "$*" >> "$MXRF_CAPTURE"
STUB

cat > "$TMP_DIR/stubs/redshift" <<'STUB'
#!/usr/bin/env bash
printf 'redshift %s\n' "$*" >> "$MXRF_CAPTURE"
STUB

chmod +x "$TMP_DIR/stubs/"*
export HOME="$TMP_DIR/home"
unset XDG_CONFIG_HOME XDG_DATA_HOME   # tests must never touch the real user config
export PATH="$TMP_DIR/stubs:$PATH"
export MXRF_CAPTURE="$TMP_DIR/commands.log"

choices=(
  "Candle" "Candle Dim" "Ember" "Ember Dim"
  "Warm Incandescent" "Incandescent" "Incandescent Dim"
  "Halogen" "Fluorescent" "Sunlight" "Classic f.lux"
  "Reduce Eyestrain" "Movie Mode" "Darkroom Mode" "Reset"
)
expected=(
  "redshift-gtk -m randr -t 2700:1900"
  "redshift-gtk -m randr -t 2700:1900 -b 0.85:0.65"
  "redshift-gtk -m randr -t 1900:1200"
  "redshift-gtk -m randr -t 1900:1200 -b 0.70:0.50"
  "redshift-gtk -m randr -t 2700:2300"
  "redshift-gtk -m randr -t 2700:2700"
  "redshift-gtk -m randr -t 2700:2700 -b 0.75:0.75"
  "redshift-gtk -m randr -t 3400:3400"
  "redshift-gtk -m randr -t 4200:4200"
  "redshift-gtk -m randr -t 5500:5500"
  "redshift-gtk -m randr -t 6500:3400"
  "redshift-gtk -m randr -t 5500:2700"
  "redshift -m randr -P -O 3400 -g 1.1:1.1:1.1"
  "redshift -m randr -P -O 1200 -g 1.0:0.0:0.0"
  "redshift -m randr -x"
)

for index in "${!choices[@]}"; do
  : > "$MXRF_CAPTURE"
  export MXRF_CHOICE="${choices[$index]}"
  "$ROOT/bin/mx-redflux" presets >/dev/null
  expected_line="${expected[$index]}"
  for attempt in {1..30}; do
    if grep -Fqx -- "$expected_line" "$MXRF_CAPTURE" 2>/dev/null; then
      break
    fi
    sleep 0.05
  done
  if ! grep -Fqx -- "$expected_line" "$MXRF_CAPTURE"; then
    echo "Preset mapping failed: ${choices[$index]} (expected: $expected_line)" >&2
    exit 1
  fi
done

echo "Graphical preset command-mapping tests passed."

# ---- v1.2: list, set-location, panel menu builder ----
count=$("$ROOT/bin/mx-redflux" list | wc -l)
[[ "$count" -eq 15 ]] || { echo "Expected 15 presets in 'mx-redflux list', got $count" >&2; exit 1; }
# Every listed id must be a command mx-redflux actually accepts.
while IFS=$'\t' read -r preset_id _; do
  : > "$MXRF_CAPTURE"
  "$ROOT/bin/mx-redflux" "$preset_id" >/dev/null 2>&1 || { echo "Listed preset not runnable: $preset_id" >&2; exit 1; }
done < <("$ROOT/bin/mx-redflux" list)
echo "Preset list matches runnable commands."

if "$ROOT/bin/mx-redflux" set-location abc 1 >/dev/null 2>&1; then echo "set-location accepted bad input" >&2; exit 1; fi
if "$ROOT/bin/mx-redflux" set-location 95 0 >/dev/null 2>&1; then echo "set-location accepted out-of-range latitude" >&2; exit 1; fi
"$ROOT/bin/mx-redflux" set-location 53.35 -6.26 >/dev/null
grep -qx 'lat=53.35' "$HOME/.config/redshift.conf"
grep -qx 'lon=-6.26' "$HOME/.config/redshift.conf"
if grep -Eq '^[[:space:]]*#' "$HOME/.config/redshift.conf"; then echo "set-location wrote a hash comment" >&2; exit 1; fi
echo "set-location tests passed."

# Panel builder against a stateful fake xfconf-query.
mkdir -p "$TMP_DIR/xbin"
cat > "$TMP_DIR/xbin/xfconf-query" <<'STUB'
#!/usr/bin/env python3
import json, os, sys
DB = os.environ["MXRF_XDB"]
db = json.load(open(DB)) if os.path.exists(DB) else {"/panels/panel-1/plugin-ids": [1, 2], "/plugins/plugin-1": "whiskermenu"}
a = sys.argv[1:]; prop = None; vals = []; mode = "read"; arr = False; types = []; i = 0
while i < len(a):
    x = a[i]
    if x == "-p": prop = a[i + 1]; i += 1
    elif x == "-l": mode = "list"
    elif x == "-lv": mode = "listv"
    elif x == "-r": mode = "rm"
    elif x == "-a": arr = True
    elif x == "-t": types.append(a[i + 1]); i += 1
    elif x == "-s": vals.append(a[i + 1]); mode = "set"; i += 1
    elif x == "-c": i += 1
    i += 1
if mode in ("list", "listv"):
    for k in sorted(db): print(k if mode == "list" else "%s  %s" % (k, db[k]))
elif mode == "set":
    db[prop] = [int(v) if t == "int" else v for v, t in zip(vals, types)] if arr else vals[0]
elif mode == "rm":
    for k in [k for k in db if k == prop or k.startswith(prop + "/")]: del db[k]
else:
    v = db.get(prop)
    if v is None: sys.exit(1)
    if isinstance(v, list):
        print("Value is an array with %d items:\n" % len(v)); [print(x) for x in v]
    else: print(v)
json.dump(db, open(DB, "w"))
STUB
printf '#!/usr/bin/env bash\nexit 0\n' > "$TMP_DIR/xbin/xfce4-panel"
chmod +x "$TMP_DIR/xbin/"*
export MXRF_XDB="$TMP_DIR/xdb.json" MX_REDFLUX_BIN="$ROOT/bin/mx-redflux"
PATH="$TMP_DIR/xbin:$PATH" "$ROOT/bin/mx-redflux-panel" add 1 >/dev/null
python3 - "$MXRF_XDB" "$HOME" <<'PY'
import json, os, sys
db = json.load(open(sys.argv[1])); home = sys.argv[2]
assert db["/panels/panel-1/plugin-ids"] == [1, 2, 3], db["/panels/panel-1/plugin-ids"]
assert db["/plugins/plugin-3"] == "launcher"
items = db["/plugins/plugin-3/items"]
assert len(items) == 15, len(items)
folder = os.path.join(home, ".config/xfce4/panel/launcher-3")
assert sorted(os.listdir(folder)) == sorted(items)
assert "Exec=" in open(os.path.join(folder, items[0])).read()
PY
sleep 1
PATH="$TMP_DIR/xbin:$PATH" "$ROOT/bin/mx-redflux-panel" add 1 >/dev/null   # re-adding must not duplicate
python3 - "$MXRF_XDB" <<'PY'
import json, sys
assert json.load(open(sys.argv[1]))["/panels/panel-1/plugin-ids"] == [1, 2, 3]
PY
PATH="$TMP_DIR/xbin:$PATH" "$ROOT/bin/mx-redflux-panel" remove >/dev/null
python3 - "$MXRF_XDB" <<'PY'
import json, sys
db = json.load(open(sys.argv[1]))
assert db["/panels/panel-1/plugin-ids"] == [1, 2] and not [k for k in db if "plugin-3" in k]
PY
echo "Panel menu add/re-add/remove tests passed."
