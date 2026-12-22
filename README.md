# Keep Awake (`com.reaperg0d.keepawake`)

A minimal KDE Plasma 6.6+ top-bar widget styled with **macOS Golden Gate Liquid Glass** theming to keep your screen awake on demand.

## Features

- **Native Plasma Power Inhibition** — uses `org.kde.plasma.private.batterymonitor`'s `InhibitionControl`, so it integrates directly with KDE PowerDevil and automatically releases when closed or toggled off.
- **macOS Golden Gate Liquid Glass UI** — uses `org.kde.mac.tahoe.launcher` (`GlassSettings`, `ControlGlass`, `AdaptiveContrast`, `MaterialSample`, `WallpaperInk`, `DockToolTip`) with `hint-clear-surface` detection, specular glass rim, and automatic fallback to standard Plasma dialog if the native module is absent.
- **Duration Presets & Quick Extend** — Indefinitely, 15 min, 30 min, 1 hour, 2 hours, 4 hours, live countdown bar, and `+15m` extend button.
- **Other App Awareness** — displays other applications currently inhibiting sleep when active.
- **Customizable Icon & Behavior** — Coffee Cup, Eye, or Sun/Moon template icons, optional amber active dot, optional inline countdown timer, and configurable left/middle click behavior.

## Installation

```bash
chmod +x install.sh
./install.sh
```

Add to your top panel:
- **GUI:** Right-click your top panel → **Enter Edit Mode** → **Add Widgets…** → search **Keep Awake**.
- **CLI:** `./install.sh --add-to-panel`

Other script options:
- `./install.sh --package [output.plasmoid]` — build a distributable `.plasmoid` archive.
- `./install.sh --uninstall` — remove the widget.

## Controls

| Action | Default behavior |
| --- | --- |
| **Left-click** | Opens the Golden Gate Liquid Glass popover (configurable to instant toggle) |
| **Middle-click** | Performs the opposite action (instant toggle by default) |
| **Right-click** | Quick actions: Toggle, 30 min, 1 hour, Indefinitely, and Settings |

## Testing

```bash
node tests/test_awake_logic.mjs
```
