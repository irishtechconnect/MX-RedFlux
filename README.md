# MX-RedFlux 🌅

**MX-RedFlux** is a graphical preset launcher for [Redshift](https://github.com/jonls/redshift). It brings familiar f.lux-style colour-temperature profiles, optional dimming, and quick access from the XFCE application menu and panel.

MX-RedFlux does not modify Redshift itself. It installs a small Bash command and a graphical preset chooser that control the Redshift packages provided by your distribution.

## Features

- **Colour presets:** Candle, Ember, Warm Incandescent, Incandescent, Halogen, Fluorescent, Sunlight, Classic f.lux and Reduce Eyestrain.
- **Dimmed profiles:** Candle Dim, Ember Dim and Incandescent Dim.
- **Special modes:** Movie Mode and Darkroom Mode.
- **Graphical preset chooser:** Select a profile with YAD.
- **XFCE integration:** Application-menu entry, login autostart and optional panel launcher.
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

### Add MX-RedFlux to the XFCE panel

1. Right-click an empty area of the XFCE panel.
2. Select **Panel → Add New Items → Launcher**.
3. Open the new Launcher's **Properties**.
4. Add an item with this command: `~/.local/bin/mx-redflux presets`.
5. Choose the MX-RedFlux icon if desired.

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

Run `mx-redflux --help` for the command summary.

## Uninstallation

From the repository directory, run:

```bash
bash ./uninstall.sh
```

The uninstaller removes MX-RedFlux's launcher, icon and autostart files. It preserves your Redshift configuration and does not remove Redshift packages.

## Credits and licence

MX-RedFlux is an independent wrapper and preset launcher built on top of [Redshift](https://github.com/jonls/redshift), originally written by Jon Lund Steffensen and distributed under GPL-3.0. MX-RedFlux's own scripts are offered under GPL-3.0-or-later.
