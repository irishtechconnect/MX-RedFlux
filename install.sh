#!/bin/bash
set -e

echo "Installing MX-RedFlux v1.0..."

if ! command -v redshift-gtk >/dev/null 2>&1; then
  echo "Redshift not found. Installing redshift-gtk..."
  sudo apt update && sudo apt install -y redshift-gtk
fi

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/icons" "$HOME/.config/autostart"
cp bin/mx-redflux "$HOME/.local/bin/mx-redflux"
chmod +x "$HOME/.local/bin/mx-redflux"
cp icons/mx-redflux.svg "$HOME/.local/share/icons/mx-redflux.svg"

# Optional coordinate setup
read -p "Enter your Latitude (or press Enter to skip/use auto-location): " USER_LAT
if [ -n "$USER_LAT" ]; then
  read -p "Enter your Longitude: " USER_LON
  cat << CONF > "$HOME/.config/redshift.conf"
[redshift]
temp-day=2700
temp-night=1900
fade=1
location-provider=manual

[manual]
lat=$USER_LAT
lon=$USER_LON
CONF
fi

# Set Candle mode on login
cat << AUTO > "$HOME/.config/autostart/redshift-gtk.desktop"
[Desktop Entry]
Hidden=true
AUTO

cat << AUTO > "$HOME/.config/autostart/mx-redflux.desktop"
[Desktop Entry]
Type=Application
Name=MX-RedFlux (Candle 2700K -> 1900K)
Comment=Start Redshift in 2700K-1900K Candle mode
Exec=$HOME/.local/bin/mx-redflux candle
Icon=$HOME/.local/share/icons/mx-redflux.svg
Terminal=false
OnlyShowIn=XFCE;
AUTO

echo "Done! Add ~/.local/bin/mx-redflux presets to your XFCE Panel Launcher to get started."
