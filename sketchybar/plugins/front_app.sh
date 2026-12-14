#!/usr/bin/env bash
# Nombre de la app con foco. SketchyBar lo manda en $INFO.
[[ "$SENDER" == front_app_switched ]] && sketchybar --set "$NAME" label="$INFO"
