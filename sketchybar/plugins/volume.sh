#!/usr/bin/env bash
# Volumen: SketchyBar manda el nivel (0-100) en $INFO al cambiar.

# shellcheck source=../colors.sh
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"

vol="${INFO:-}"
[[ -z "$vol" ]] && vol="$(osascript -e 'output volume of (get volume settings)')"
[[ "$vol" =~ ^[0-9]+$ ]] || vol=0

case "$vol" in
  0)            icon= color="$GREY" ;;
  [1-9]|[1-3][0-9]) icon= color="$PAPER" ;;
  *)            icon= color="$PAPER" ;;
esac

sketchybar --set "$NAME" icon="$icon" icon.color="$color" label="$vol%"
