# MX-RedFlux 🌅

**MX-RedFlux** is a graphical preset launcher for [Redshift](https://github.com/jonls/redshift). It brings familiar f.lux-style colour-temperature profiles, optional dimming, and quick access from the XFCE application menu and panel.

<p align="center"><img src="screenshots/menu.png" alt="MX-RedFlux preset menu on the XFCE panel" height="480"></p>

MX-RedFlux does not modify Redshift itself. It installs a small Bash command and a graphical preset chooser that control the Redshift packages provided by your distribution.

## Features

- **Colour presets:** Candle, Ember, Warm Incandescent, Incandescent, Halogen, Fluorescent, Sunlight, Classic f.lux and Reduce Eyestrain.
- **Dimmed profiles:** Candle Dim, Ember Dim and Incandescent Dim.
- **Special modes:** Movie Mode and Darkroom Mode.
- **Graphical preset chooser:** Select a profile with YAD.
- **One-click XFCE panel menu:** the installer can build the preset drop-down menu (shown above) for you, with no manual panel editing.
- **XFCE integration:** Application-menu entry and login autostart.
- **Diagnostics:** `mx-redflux doctor` prints a report you can paste into a bug report.
- **Configuration safety:** Existing `~/.config/redshift.conf` is preserved.

## Compatibility

- MX Linux with XFCE.
- Kali Linux with XFCE.
- Other Debian-based distributions using `apt` and XFCE may work, but are not yet officially tested.
- Requires a working graphical session and a display that supports gamma/colour-temperature adjustment. Some virtual display adapters may not support Redshift adjustments.

## Installation

Open a terminal as your **normal desktop user** (do not run the installer as root) and run:

```bash
git clone https://github.com/irishtechconnect/MX-RedFlux.git
cd MX-RedFlux
bash ./install.sh
```

The installer checks for and installs missing `redshift-gtk` and `yad` packages using `apt`. It may request your password through `sudo`.

The installer creates a default Redshift configuration only when one does not already exist. Existing configuration is preserved.

## Open the graphical menu

After installation, open **MX-RedFlux** from your desktop's application menu, or run:

```bash
~/.local/bin/mx-redflux presets
```

### The XFCE panel preset menu

During installation you are asked whether to add the preset menu to your XFCE panel (use `./install.sh --panel` or `--no-panel` to skip the question). You can also manage it later:

```bash
mx-redflux-panel add        # build the panel drop-down menu (backs up your panel settings first)
mx-redflux-panel remove     # take it away again
```

The top item is **Reset to Normal**, so a plain click on the bulb is always the safe option; use the arrow to pick a preset. If the panel menu does not appear, log out and back in once, or use the application-menu entry instead.

### Set your location

Day/night presets (Candle, Ember, Classic f.lux, Reduce Eyestrain and so on) need to know roughly where you are. MX Linux often has no geolocation service, so set it once:

```bash
mx-redflux set-location 53.35 -6.26     # your latitude and longitude (find them at latlong.net)
```

The installer offers to do this for you. It is saved only in `~/.config/redshift.conf`.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| Presets do nothing, or a notification says no location is set | `mx-redflux set-location LAT LON` |
| No panel menu | Run `mx-redflux-panel add` from inside your XFCE session, or use the application-menu entry |
| `mx-redflux: command not found` | Log out and back in so `~/.local/bin` is on your `PATH` |
| Anything else | Run `mx-redflux doctor` and open an issue with its output |

Redshift needs an X11 session; it does not work under Wayland.

## Preset commands

| Command | Profile |
| --- | --- |
| `candle` | 2700K day / 1900K night |
| `candle-dim` | Candle with reduced brightness |
| `ember` | 1900K day / 1200K night |
| `ember-dim` | Ember with reduced brightness |
| `warm-incandescent` | 2700K day / 2300K night |
| `incandescent` | 2700K all day |
| `incandescent-dim` | Incandescent with reduced brightness |
| `halogen` | 3400K all day |
| `fluorescent` | 4200K all day |
| `sunlight` | 5500K all day |
| `classic` | 6500K day / 3400K night |
| `eyestrain` | 5500K day / 2700K night |
| `movie` | Movie mode at 3400K with lifted gamma |
| `darkroom` | Red-only darkroom mode |
| `reset` | Reset Redshift colour/gamma adjustments |

Run `mx-redflux --help` for the command summary, or `mx-redflux list` for preset ids and names.

## Uninstallation

From the repository directory, run:

```bash
bash ./uninstall.sh
```

The uninstaller removes MX-RedFlux's launcher, panel menu, icon and autostart files. It preserves your Redshift configuration and does not remove Redshift packages.

## Credits and licence

MX-RedFlux is an independent wrapper and preset launcher built on top of [Redshift](https://github.com/jonls/redshift), originally written by Jon Lund Steffensen and distributed under GPL-3.0. MX-RedFlux's own scripts are offered under GPL-3.0-or-later; see [LICENSE](LICENSE). Not affiliated with f.lux or MX Linux.
