# Iori's Dotfiles

Personal Wayland desktop for Arch Linux: **Hyprland** (Lua config) + a custom
**Quickshell** shell, themed end to end from your wallpaper with **matugen**.

![Bar](docs/screenshots/bar.png)

| Dock | Launcher | Battery + power mode |
| :---: | :---: | :---: |
| ![Dock](docs/screenshots/dock.png) | ![Launcher](docs/screenshots/launcher.png) | ![Battery](docs/screenshots/battery.png) |

## Install

Requires Arch Linux.

```bash
git clone https://github.com/iorii1/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Installs the packages (AUR `mpvpaper` only if `yay`/`paru` is present),
enables `NetworkManager`, `bluetooth` and `power-profiles-daemon`, symlinks
the configs into `~/.config`, renders the matugen config for the clone's real
location, and seeds a fallback colour scheme. Safe to re-run: existing real
files are moved to `<name>.bak`, never clobbered.

Then log out/in, drop wallpapers into `~/Pictures/Wallpapers`, and press
`SUPER + W`.

- **Monitors:** edit `hypr/.config/hypr/monitors.lua` (`hyprctl monitors`
  lists your outputs).
- **Fonts:** JetBrainsMono Nerd Font, with Inter/Adwaita fallbacks. SF Pro /
  SF Mono are optional downloads for `~/.local/share/fonts`.

## Shell

Everything is QML in `quickshell/`: `config/` (singletons), `services/`
(PipeWire, UPower, BlueZ, MPRIS, …), `modules/` (one folder per surface),
`common/` (shared widgets).

- **Bar** — workspaces (scroll to switch), window title, cava visualiser,
  media, clock/calendar, notifications, tray with real menus, volume
  (scroll to adjust, middle-click to mute), battery, Wi-Fi, Bluetooth,
  system monitor, quick settings, power. Widgets and geometry are
  live-editable (`SUPER + ,`, stored in
  `~/.local/state/quickshell/bar.json`).
- **Dock** — hidden until the pointer reaches the bottom centre. Pinnable
  apps (right-click), a dot per window, middle-click closes a window.
- **Launcher** (`SUPER + SPACE`) — fuzzy search ranked by match quality and
  frecency, with `.desktop` actions, arithmetic, `>` shell commands, and
  shell verbs ("cpu", "shut", …).
- **Overview** (`SUPER + TAB`) — workspace grid, keyboard navigable, drag
  windows between workspaces.
- **Clipboard** (`SUPER + V`) — cliphist history with image thumbnails,
  search, delete and pin.
- **Notifications** (`SUPER + N`) — the shell is the notification daemon:
  persistent grouped history, per-app mute, inline replies, actions, toast
  popups, do-not-disturb.
- **Media** (`SUPER + SHIFT + M`) — MPRIS controls with a player switcher.
- **System monitor** (`SUPER + SHIFT + D`) — CPU/memory/temperature/disk/
  network from `/proc` and `/sys`; the bar button turns red past 90% / 85°C.
- **Quick settings** (`SUPER + SHIFT + ,`) — light/dark (re-runs the matugen
  pipeline desktop-wide), night light, keep-awake, do-not-disturb.
- **Audio** (`SUPER + A`) — output/input switching and a per-app mixer.
- **Capture** — region/window/output/screen shots land in a preview
  (Copy / Save / Annotate in satty / Discard); recording has a bar
  indicator. Shots: `~/Pictures/Screenshots`, recordings:
  `~/Videos/Screencasts`.
- **Polkit agent** — auth prompts drawn by the shell. Locking is hyprlock
  (`SUPER + Escape`).
- **OSD** — volume/mic/brightness overlays reacting to any change.
- **Power menu** (`SUPER + P`) — hold-to-confirm lock/suspend/logout/
  reboot/off.
- **State toasts** — charger, low battery, DND, audio-device, night-light
  and keep-awake changes announced as notifications.

Panels are keyboard driven (Esc closes, arrows/Tab navigate, Return
activates) and reachable over IPC:

```bash
qs ipc call <target> toggle|open|close
# targets: launcher clipboard notifications overview settings quicksettings
#          dashboard network bluetooth battery audio calendar media power dock
qs ipc call capture region|window|output|screen|record
qs ipc call osd volume|brightness|mic
qs ipc call theme reloadColors
```

Dev notes: `qs-lint` runs qmllint over `quickshell/` (CI too, on QML
changes); shellcheck covers the shell scripts in CI; `qs-log` (fish
function) tails the running shell's log.

## Keybindings

Full list in `hypr/.config/hypr/keybinds.lua`. `SUPER` = Mod4.

| Keys | Action |
| :--- | :--- |
| `SUPER + SPACE` / `V` / `N` / `TAB` | Launcher / clipboard / notifications / overview |
| `SUPER + ,` / `SHIFT + ,` | Bar settings / quick settings |
| `SUPER + A` / `B` / `C` / `P` | Audio / Bluetooth / calendar / power |
| `SUPER + SHIFT + M` / `D` | Media / system monitor |
| `SUPER + W` | Wallpaper picker |
| `SUPER + RETURN` / `Q` | Terminal / close window |
| `SUPER + F` / `SHIFT + SPACE` | Fullscreen / toggle floating |
| `SUPER + 1-9`, `SHIFT + 1-9` | Workspace / move window |
| `SUPER + Page_Up/Down` | Previous / next workspace |
| `SUPER + h/j/k/l` or arrows | Move focus |
| `SUPER + SHIFT + h/j/k/l` | Swap window |
| `SUPER + CTRL + h/j/k/l` | Resize window |
| `SUPER + LMB/RMB`, `CTRL + RMB` | Drag / resize / close window |
| `SUPER + R` | Reload Hyprland config |
| `SUPER + M` / `SHIFT + E` | Quit Hyprland |
| `SUPER + Escape` | Lock (hyprlock) |
| `Print` / `SHIFT + Print` / `CTRL + Print` | Screenshot: screen / region / output |
| `SUPER + SHIFT + S` / `W` / `R` | Screenshot: region / window, recording toggle |

Media, volume and brightness keys work while locked; `SHIFT + volume`
toggles the mic, `SHIFT + brightness` jumps to min/max. Two- and
three-finger touchpad swipes move focus/workspace.

## Theming

Picking a wallpaper runs `wallpaper-picker/dotfiless_matugen.sh`: normalise
the image to PNG, use a greyscale scheme for monochrome wallpapers
(otherwise Material You falls back to stock blue), regenerate the eight
templates in `matugen/templates/` in the mode stored in
`~/.local/state/quickshell/theme.json`, then reload Quickshell, Hyprland
and kitty (`SIGUSR1`). Flipping light/dark in quick settings re-runs the
same pipeline. Logs: `/tmp/dotfiless-matugen.log`. Generated outputs are
gitignored.

## Components

| Role | Tools |
| :--- | :--- |
| Compositor | Hyprland |
| Shell (bar, launcher, notifications, OSD, polkit) | Quickshell |
| Theming | matugen |
| Terminal | kitty |
| Lock / idle | hyprlock + hypridle |
| Audio | PipeWire / WirePlumber |
| Screenshots | grim + slurp + satty |
| Recording | wf-recorder |
| Night light | wlsunset |
| Wallpaper | awww (+ `mpvpaper` from AUR for video) |
| Clipboard | wl-clipboard + cliphist |
| Visualiser | cava |
| System info | fastfetch |
| CLI shell | fish + starship |

## Known limitations

- Enterprise (802.1X) Wi-Fi needs `nmtui` once for certificates/identity.
- The calendar is a month grid plus weather — no CalDAV/ICS.
- The overview shows app icons, not live previews (no screencopy item).

## Uninstall

`install.sh` only creates symlinks; remove them:

```bash
rm -f ~/.config/hypr/{hyprland,monitors,keybinds,autostart,colors}.lua \
      ~/.config/hypr/{hyprlock,hypridle,hyprlock-colors}.conf \
      ~/.config/kitty/{kitty,colors}.conf \
      ~/.config/xdg-desktop-portal/hyprland-portals.conf \
      ~/.local/bin/{qs-keep-awake,qs-lint}
rm -f ~/.config/{quickshell,fastfetch,fish,cava,gtk-3.0,gtk-4.0}
rm -rf ~/.config/matugen ~/.local/state/quickshell ~/.cache/quickshell
```

Anything moved aside by the installer remains as `<name>.bak`.

## Credits

- [qs-wallpaper-picker](https://github.com/magetsu002/qs-wallpaper-picker)
  by magetsu002 — `wallpaper-picker/` holds the local overlay + theming hook.
- Hyprland bezier curves and some binds adapted from
  [mango](https://github.com/DreamMaoMao/mango).
- Motion cues from [Caelestia](https://github.com/caelestia-dots/shell) and
  [Noctalia](https://github.com/noctalia-dev/noctalia-shell).

MIT — see [LICENSE](LICENSE).
