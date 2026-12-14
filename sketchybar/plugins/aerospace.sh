#!/usr/bin/env bash
# Pinta los workspaces de AeroSpace (items space.1..9) en una sola llamada:
#   foco          -> fondo rosa, número en tinta
#   visible en otro monitor -> borde ácido
#   con ventanas  -> papel
#   vacío         -> gris
# Cada workspace se dibuja en el monitor donde AeroSpace lo tiene asignado.

# shellcheck source=../colors.sh
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"

focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
nonempty=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ')"

args=()
while IFS='|' read -r sid display visible; do
  [[ "$sid" =~ ^[1-9]$ ]] || continue
  color="$GREY" bg="$TRANSPARENT" border=0
  case "$nonempty " in *" $sid "*) color="$PAPER" ;; esac
  [[ "$visible" == true ]] && border=2
  if [[ "$sid" == "$focused" ]]; then
    color="$INK" bg="$PINK" border=0
  fi
  args+=(--set "space.$sid"
    display="$display"
    label.color="$color"
    background.color="$bg"
    background.border_color="$ACID"
    background.border_width="$border")
done < <(aerospace list-workspaces --all \
  --format '%{workspace}|%{monitor-appkit-nsscreen-screens-id}|%{workspace-is-visible}')

[[ ${#args[@]} -gt 0 ]] && sketchybar "${args[@]}"
