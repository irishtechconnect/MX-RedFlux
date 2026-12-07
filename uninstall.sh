#!/bin/bash
# MX-RedFlux uninstaller
# SPDX-License-Identifier: GPL-3.0-or-later

set -u

pkill -x redshift-gtk 2>/dev/null || true
pkill -x redshift 2>/dev/null || true
redshift -x 2>/dev/null || true

rm -f "$HOME/.local/bin/mx-redflux"
rm -f "$HOME/.local/share/icons/mx-redflux.svg"
rm -f "$HOME/.local/share/applications/mx-redflux.desktop"
rm -f "$HOME/.config/autostart/mx-redflux.desktop"
rm -f "$HOME/.config/autostart/redshift-gtk.desktop"

# Leave ~/.config/redshift.conf untouched: it may be user-owned.
echo "MX-RedFlux files removed. Your Redshift configuration was preserved."
echo "Any Redshift packages installed by MX-RedFlux were left in place."
