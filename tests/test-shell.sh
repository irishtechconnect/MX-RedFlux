#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

bash -n "$ROOT/bin/mx-redflux"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/uninstall.sh"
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
