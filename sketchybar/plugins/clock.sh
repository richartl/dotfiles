#!/usr/bin/env bash
# Fecha y hora en español: "lun 14 dic  12:30".
# macOS pone punto a las abreviaturas en español ("lun."); se quitan.
sketchybar --set "$NAME" label="$(LC_TIME=es_ES.UTF-8 date '+%a %d %b  %H:%M' | tr -d .)"
