#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$1"; }

if ! command -v pacman >/dev/null 2>&1; then
    echo "This installer is Arch Linux only (needs pacman)." >&2
    exit 1
fi

OFFICIAL_PKGS=(
    hyprland quickshell matugen hyprlock hypridle
    kitty fish fastfetch starship
    cava playerctl imagemagick libheif ffmpeg qt6-base awww wlsunset
    wl-clipboard cliphist brightnessctl grim slurp satty wf-recorder libnotify curl
    networkmanager bluez bluez-utils upower power-profiles-daemon wireplumber polkit
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk ttf-jetbrains-mono-nerd inter-font
    papirus-icon-theme git python-dbus python-gobject
)
AUR_PKGS=(mpvpaper)

info "Installing official packages (pacman)..."
sudo pacman -S --needed --noconfirm "${OFFICIAL_PKGS[@]}"

AUR_HELPER=""
if command -v yay >/dev/null 2>&1; then
    AUR_HELPER=yay
elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER=paru
fi

if [ -n "$AUR_HELPER" ]; then
    info "Installing AUR packages ($AUR_HELPER): ${AUR_PKGS[*]}"
    "$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}"
else
    warn "No AUR helper (yay/paru) found -- skipping: ${AUR_PKGS[*]}"
    warn "mpvpaper = video wallpaper support (needed for video wallpapers only)."
    warn "Install an AUR helper and re-run, or install these manually."
fi

info "Enabling system services..."
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon

link_path() {
    local target="$1" source="$2"
    mkdir -p "$(dirname -- "$target")"
    if [ -L "$target" ]; then
        :
    elif [ -e "$target" ]; then
        warn "Backing up existing $target -> $target.bak"
        mv -- "$target" "$target.bak"
    fi
    ln -sfn -- "$source" "$target"
    echo "  $target -> $source"
}

info "Symlinking configs..."
for app in fastfetch fish cava gtk-3.0 gtk-4.0; do
    link_path "$HOME/.config/$app" "$REPO_DIR/$app/.config/$app"
done
link_path "$HOME/.config/quickshell" "$REPO_DIR/quickshell"

link_path "$HOME/.config/kitty/kitty.conf" "$REPO_DIR/kitty/.config/kitty/kitty.conf"
link_path "$HOME/.config/kitty/colors.conf" "$REPO_DIR/kitty/.config/kitty/colors.conf"

for f in hyprland.lua monitors.lua keybinds.lua autostart.lua hyprlock.conf hypridle.conf hyprlock-colors.conf colors.lua; do
    link_path "$HOME/.config/hypr/$f" "$REPO_DIR/hypr/.config/hypr/$f"
done

link_path "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf" "$REPO_DIR/hypr/.config/xdg-desktop-portal/hyprland-portals.conf"

link_path "$HOME/.local/bin/qs-keep-awake" "$REPO_DIR/scripts/.local/bin/qs-keep-awake"
link_path "$HOME/.local/bin/qs-lint" "$REPO_DIR/scripts/.local/bin/qs-lint"

info "Rendering matugen config for $REPO_DIR..."
mkdir -p "$HOME/.config/matugen"
sed "s|@REPO_DIR@|$REPO_DIR|g" \
    "$REPO_DIR/matugen/config.toml.template" > "$HOME/.config/matugen/config.toml"
echo "  $HOME/.config/matugen/config.toml"

info "Seeding the colour scheme (until you pick a wallpaper)..."
if matugen color hex "#8aadf4" -c "$HOME/.config/matugen/config.toml" -m dark >/dev/null 2>&1; then
    echo "  generated colours for quickshell, hyprland, hyprlock, kitty, cava, fastfetch, gtk3, gtk4"
else
    warn "matugen could not seed the theme; everything will use its built-in fallback"
    warn "until you pick a wallpaper with SUPER+W."
fi

if command -v gsettings >/dev/null 2>&1; then
    info "Setting GTK defaults (dark, Adwaita-dark)..."
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true
fi

mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/.cache/quickshell"

PICKER_DIR="$HOME/.local/share/qs-wallpaper-picker"
if [ ! -d "$PICKER_DIR" ]; then
    info "Cloning qs-wallpaper-picker..."
    git clone https://github.com/magetsu002/qs-wallpaper-picker.git "$PICKER_DIR"
else
    info "qs-wallpaper-picker already present at $PICKER_DIR, updating overlay files only."
fi
mkdir -p "$PICKER_DIR/config" "$PICKER_DIR/scripts"
cp "$REPO_DIR/wallpaper-picker/Settings.qml" "$PICKER_DIR/config/Settings.qml"
cp "$REPO_DIR/wallpaper-picker/dotfiless_matugen.sh" "$PICKER_DIR/scripts/dotfiless_matugen.sh"
chmod +x "$PICKER_DIR/scripts/dotfiless_matugen.sh"

echo
info "Done."
echo "  Log out and back into Hyprland (or reboot) to pick up autostart changes."
echo "  Colors default to a fixed palette until you pick a wallpaper: drop images"
echo "  into ~/Pictures/Wallpapers, then press SUPER+W."
