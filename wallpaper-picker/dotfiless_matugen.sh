#!/usr/bin/env bash
set -u

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper_picker"
LAST="$CACHE_DIR/last_wallpaper"
LOG="/tmp/dotfiless-matugen.log"

[[ -f "$LAST" ]] || exit 0

stored_path="$(cut -d'|' -f2- "$LAST")"
DEFAULT_SOURCE="${QS_WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"

if [[ "$stored_path" = /* ]]; then
    wallpaper="$stored_path"
else
    wallpaper="$DEFAULT_SOURCE/$stored_path"
fi

[[ -f "$wallpaper" ]] || exit 0

MODE=dark
MODE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/theme.json"
if [[ -f "$MODE_FILE" ]]; then
    stored_mode="$(sed -n 's/.*"mode"[[:space:]]*:[[:space:]]*"\([a-z]*\)".*/\1/p' "$MODE_FILE" | head -1)"
    [[ "$stored_mode" == "light" ]] && MODE=light
fi

work_png="$(mktemp -t dotfiless-matugen-XXXXXX.png)"
trap 'rm -f "$work_png"' EXIT

{
    echo "===== $(date) ====="

    if ! magick "$wallpaper" -resize '600x600>' "$work_png" 2>/dev/null \
        && ! ffmpeg -hide_banner -loglevel error -y -i "$wallpaper" \
            -frames:v 1 -vf "scale='min(600,iw)':-1" "$work_png"; then
        echo "could not decode $wallpaper -- leaving theme unchanged"
        exit 0
    fi

    MONO_SAT_LEVEL=25   # saturation (%) at which a pixel counts as "colourful"
    MONO_MAX_PCT=1      # below this % of colourful pixels, treat as monochrome

    colour_pct="$(magick "$work_png" -colorspace HSB -channel G -separate +channel \
        -threshold "${MONO_SAT_LEVEL}%" -format "%[fx:mean*100]" info:)"

    scheme_args=()
    if awk -v v="$colour_pct" -v t="$MONO_MAX_PCT" 'BEGIN { exit !(v < t) }'; then
        echo "monochrome wallpaper (${colour_pct}% colourful) -- using scheme-monochrome"
        scheme_args=(-t scheme-monochrome)
    fi

    matugen image "$work_png" -c "$HOME/.config/matugen/config.toml" -m "$MODE" \
        --prefer saturation "${scheme_args[@]}"
    qs ipc call theme reloadColors
    hyprctl reload
    killall -SIGUSR1 kitty 2>/dev/null || true
} >>"$LOG" 2>&1
