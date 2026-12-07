#!/bin/bash
killall redshift-gtk redshift 2>/dev/null || true
redshift -x 2>/dev/null || true
rm -f "$HOME/.local/bin/mx-redflux"
rm -f "$HOME/.local/share/icons/mx-redflux.svg"
rm -f "$HOME/.config/autostart/mx-redflux.desktop"
rm -f "$HOME/.config/autostart/redshift-gtk.desktop"
echo "MX-RedFlux uninstalled and default Redshift behavior restored."
