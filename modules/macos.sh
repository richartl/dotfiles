# shellcheck shell=bash disable=SC2034
DESC="Ajustes de macOS para tiling (Mission Control, Spaces) y Finder"
DEPS=""

# dominio|clave|tipo|valor (los mismos valores que la Mac original).
MACOS_DEFAULTS=(
  # Mission Control agrupa ventanas por app: recomendado por AeroSpace.
  "com.apple.dock|expose-group-apps|bool|1"
  # Dock oculto: con tiling las ventanas usan toda la pantalla; aparece abajo al
  # llevar el mouse.
  "com.apple.dock|autohide|bool|1"
  # "Las pantallas tienen Spaces separados" APAGADO: recomendado por AeroSpace
  # con varios monitores. Requiere cerrar sesión para aplicar.
  "com.apple.spaces|spans-displays|bool|1"
  # Finder: archivos ocultos y extensiones visibles.
  "com.apple.finder|AppleShowAllFiles|bool|1"
  "NSGlobalDomain|AppleShowAllExtensions|bool|1"
)

# defaults read devuelve 1/0 para bool, pero también YES/NO si se escribió como string.
current_value() {
  local v
  v="$(defaults read "$1" "$2" 2>/dev/null)" || return 0
  case "$v" in YES|true) echo 1 ;; NO|false) echo 0 ;; *) echo "$v" ;; esac
}

is_installed() {
  [[ "$(os_name)" == macos ]] || return 0
  local entry domain key type value
  for entry in "${MACOS_DEFAULTS[@]}"; do
    IFS='|' read -r domain key type value <<<"$entry"
    [[ "$(current_value "$domain" "$key")" == "$value" ]] || return 1
  done
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "macos solo aplica en macOS"; return 0; }
  local entry domain key type value restart=""
  for entry in "${MACOS_DEFAULTS[@]}"; do
    IFS='|' read -r domain key type value <<<"$entry"
    if [[ "$(current_value "$domain" "$key")" == "$value" ]]; then
      ok "$domain $key ya es $value"
    else
      local arg="$value"
      [[ "$type" == bool ]] && { [[ "$value" == 1 ]] && arg=true || arg=false; }
      defaults write "$domain" "$key" "-$type" "$arg"
      ok "$domain $key = $arg"
      # Reiniciar el Dock no siempre aplica autohide; System Events sí.
      if [[ "$domain $key" == "com.apple.dock autohide" ]]; then
        osascript -e "tell application \"System Events\" to set autohide of dock preferences to $arg" >/dev/null ||
          warn "Activa 'Ocultar el Dock automáticamente' en Ajustes > Escritorio y Dock"
      fi
      case "$domain" in
        com.apple.dock)   [[ "$restart" == *Dock* ]]   || restart="$restart Dock" ;;
        com.apple.finder) [[ "$restart" == *Finder* ]] || restart="$restart Finder" ;;
        com.apple.spaces) warn "spans-displays aplica al cerrar sesión" ;;
      esac
    fi
  done
  local app
  for app in $restart; do killall "$app" 2>/dev/null || true; done
}
