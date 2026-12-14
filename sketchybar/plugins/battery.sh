#!/usr/bin/env bash
# Batería: se oculta en Macs sin batería. Rojo sangre bajo 20%.

# shellcheck source=../colors.sh
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"

info="$(pmset -g batt)"
pct="$(grep -Eo '[0-9]+%' <<<"$info" | head -1 | tr -d '%')"

if [[ -z "$pct" ]]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

case "$pct" in
  100|9[0-9]) icon= ;;
  [6-8][0-9]) icon= ;;
  [3-5][0-9]) icon= ;;
  [1-2][0-9]) icon= ;;
  *)          icon= ;;
esac

color="$PAPER"
(( pct < 20 )) && color="$BLOOD"
if grep -q 'AC Power' <<<"$info"; then
  icon=
  color="$XEROX"
fi

sketchybar --set "$NAME" drawing=on icon="$icon" icon.color="$color" label="$pct%"
