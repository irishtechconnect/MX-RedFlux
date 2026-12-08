#!/bin/bash
# MX-RedFlux uninstaller
# SPDX-License-Identifier: GPL-3.0-or-later

set -u

[[ -x "$HOME/.local/bin/mx-redflux-panel" ]] && "$HOME/.local/bin/mx-redflux-panel" remove 2>/dev/null || true
pkill -x redshift-gtk 2>/dev/null || true
pkill -x redshift 2>/dev/null || true
redshift -x 2>/dev/null || true

rm -f "$HOME/.local/bin/mx-redflux" "$HOME/.local/bin/mx-redflux-panel"
rm -rf "$HOME/.config/mx-redflux"
rm -f "$HOME/.local/share/icons/mx-redflux.svg"
rm -f "$HOME/.local/share/applications/mx-redflux.desktop"
rm -f "$HOME/.config/autostart/mx-redflux.desktop"
# Restore a pre-existing Redshift autostart entry, if the installer backed it up.
backup="$HOME/.local/share/mx-redflux/backups/redshift-gtk.desktop"
if [[ -f "$backup" ]]; then
  mkdir -p "$HOME/.config/autostart"
  cp -p "$backup" "$HOME/.config/autostart/redshift-gtk.desktop"
else
  rm -f "$HOME/.config/autostart/redshift-gtk.desktop"
fi
rm -rf "$HOME/.local/share/mx-redflux"

# Leave ~/.config/redshift.conf untouched: it may be user-owned.
echo "MX-RedFlux files removed. Your Redshift configuration was preserved."
echo "Any Redshift packages installed by MX-RedFlux were left in place."
