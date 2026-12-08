#!/bin/bash
# MX-RedFlux v1.1 installer
# SPDX-License-Identifier: GPL-3.0-or-later

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
ICON_DIR="$HOME/.local/share/icons"
APP_DIR="$HOME/.local/share/applications"
AUTOSTART_DIR="$HOME/.config/autostart"
CONFIG_DIR="$HOME/.config"
DATA_DIR="$HOME/.local/share/mx-redflux"
BACKUP_DIR="$DATA_DIR/backups"

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

command -v apt-get >/dev/null 2>&1 || die "This installer currently supports Debian-based systems with apt (including MX Linux and Kali)."

echo "Installing MX-RedFlux v1.1..."

if [[ $EUID -eq 0 ]]; then
  die "Please run this installer as your normal desktop user, not root. Use sudo only when prompted for package installation."
fi

packages=()
command -v redshift-gtk >/dev/null 2>&1 || packages+=(redshift-gtk)
command -v yad >/dev/null 2>&1 || packages+=(yad)

if (("${#packages[@]}" > 0)); then
  echo "Required packages: ${packages[*]}"
  command -v sudo >/dev/null 2>&1 || die "sudo is required to install missing packages: ${packages[*]}"
  sudo apt-get update
  sudo apt-get install -y "${packages[@]}"
fi

mkdir -p "$BIN_DIR" "$ICON_DIR" "$APP_DIR" "$AUTOSTART_DIR" "$BACKUP_DIR"
install -m 0755 "$SCRIPT_DIR/bin/mx-redflux" "$BIN_DIR/mx-redflux"
install -m 0644 "$SCRIPT_DIR/icons/mx-redflux.svg" "$ICON_DIR/mx-redflux.svg"

# Redshift uses an INI parser: semicolon comments are supported; hash comments are not.
# Generate a minimal valid config and safely migrate the malformed template shipped in v1.1.0.
if [[ ! -f "$CONFIG_DIR/redshift.conf" ]]; then
  cat > "$CONFIG_DIR/redshift.conf" <<'CONF'
[redshift]
temp-day=2700
temp-night=1900
fade=1
CONF
  chmod 0644 "$CONFIG_DIR/redshift.conf"
  echo "Created default Redshift configuration."
elif grep -Eq '^[[:space:]]*#' "$CONFIG_DIR/redshift.conf"; then
  backup_file="$BACKUP_DIR/redshift.conf.before-hash-comment-fix"
  if [[ ! -f "$backup_file" ]]; then
    cp -p "$CONFIG_DIR/redshift.conf" "$backup_file"
  fi
  sed -i '/^[[:space:]]*#/d' "$CONFIG_DIR/redshift.conf"
  echo "Removed unsupported hash-comment lines from Redshift configuration."
  echo "Original configuration backed up to: $backup_file"
else
  echo "Existing Redshift configuration preserved."
fi

# Retire the older standalone f.lux preset autostart so it cannot launch a
# second Redshift controller alongside MX-RedFlux. Keep a backup for recovery.
legacy_autostart="$AUTOSTART_DIR/flux-candle.desktop"
if [[ -f "$legacy_autostart" ]] && grep -Eq '^Exec=.*/flux-preset[[:space:]]+candle([[:space:]]|$)' "$legacy_autostart"; then
  legacy_backup="$BACKUP_DIR/flux-candle.desktop.legacy"
  if [[ ! -f "$legacy_backup" ]]; then
    cp -p "$legacy_autostart" "$legacy_backup"
  fi
  rm -f "$legacy_autostart"
  echo "Disabled legacy flux-candle autostart (backup: $legacy_backup)."
fi

# Preserve an existing per-user Redshift autostart file before disabling it.
if [[ -f "$AUTOSTART_DIR/redshift-gtk.desktop" && ! -f "$BACKUP_DIR/redshift-gtk.desktop" ]]; then
  cp -p "$AUTOSTART_DIR/redshift-gtk.desktop" "$BACKUP_DIR/redshift-gtk.desktop"
fi

# Disable stock Redshift autostart for this user; MX-RedFlux owns startup.
cat > "$AUTOSTART_DIR/redshift-gtk.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Redshift (disabled by MX-RedFlux)
Hidden=true
DESKTOP

cat > "$AUTOSTART_DIR/mx-redflux.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Version=1.0
Name=MX-RedFlux Candle
Comment=Start Redshift in Candle profile (2700K day / 1900K night)
Exec=$BIN_DIR/mx-redflux candle
Icon=$ICON_DIR/mx-redflux.svg
Terminal=false
StartupNotify=false
DESKTOP

cat > "$APP_DIR/mx-redflux.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Version=1.0
Name=MX-RedFlux
GenericName=Screen Colour Temperature
Comment=Choose f.lux-style colour temperature presets
Exec=$BIN_DIR/mx-redflux presets
Icon=$ICON_DIR/mx-redflux.svg
Terminal=false
Categories=Settings;Utility;
StartupNotify=true
DESKTOP

bash -n "$BIN_DIR/mx-redflux"
if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "$APP_DIR/mx-redflux.desktop"
fi

echo
echo "MX-RedFlux v1.1 installed successfully."
echo "Open MX-RedFlux from your Applications menu, or run:"
echo "  $BIN_DIR/mx-redflux presets"
echo
echo "To add it to an XFCE panel:"
echo "  Right-click panel > Panel > Add New Items > Launcher."
echo "  Add command: $BIN_DIR/mx-redflux presets"

# Apply the default preset immediately when installed from a graphical session.
if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
  echo "Starting the default Candle preset..."
  "$BIN_DIR/mx-redflux" candle
else
  echo "Log into your graphical desktop to start Redshift, or run:"
  echo "  $BIN_DIR/mx-redflux candle"
fi
