#!/usr/bin/env bash
# Instalador por módulos del entorno. Idempotente: se puede correr N veces.
#
#   ./bootstrap.sh                  menú para escoger módulos
#   ./bootstrap.sh aerospace nvim   instala esos módulos (y sus dependencias)
#   ./bootstrap.sh --all            instala todo
#   ./bootstrap.sh --list           muestra los módulos y si ya están instalados
#
# Compatible con el bash 3.2 que trae macOS (máquina nueva sin nada instalado).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR
# shellcheck source=lib/common.sh
source "$REPO_DIR/lib/common.sh"

OS="$(os_name)"
[[ "$OS" == unknown ]] && die "Sistema operativo no soportado: $(uname -s)"

# Orden de instalación y del menú. Cada uno vive en modules/<nombre>.sh.
MODULES=(base shell terminal git ssh nvim devops containers cli aerospace sketchybar notas claude apps macos work)
# Lo que instala --all (work es solo para la máquina del trabajo).
ALL_MODULES=(base shell terminal git ssh nvim devops containers cli aerospace sketchybar notas claude apps macos)

module() { bash "$REPO_DIR/lib/run-module.sh" "$@"; }

usage() {
  sed -n '2,7s/^# \{0,1\}//p' "$0"
}

# Imprime una línea por módulo: nombre, estado y descripción.
list_modules() {
  local m mark
  load_brew_installed
  for m in "${MODULES[@]}"; do
    if module check "$m" >/dev/null 2>&1; then
      mark=$'\033[1;32m✓\033[0m'
    else
      mark=$'\033[2m·\033[0m'
    fi
    printf '%-11s %s  %s\n' "$m" "$mark" "$(module desc "$m")"
  done
}

# Menú interactivo; imprime los módulos elegidos, uno por línea.
choose_modules() {
  local lines
  lines="$(list_modules)"
  if command -v fzf >/dev/null 2>&1; then
    printf '%s\n' "$lines" | fzf --multi --ansi --reverse --height=~70% \
      --prompt='Instalar ❯ ' --pointer='▶' --marker='✓' \
      --header=$'TAB: marcar · CTRL-A: todos · ENTER: instalar · ESC: salir\n✓ = ya instalado (correrlo de nuevo actualiza)' \
      --bind='ctrl-a:select-all' |
      awk '{ print $1 }' || true
    return 0
  fi

  # Sin fzf: menú numerado.
  local i=1 m answer n
  printf '%s\n' "$lines" | while IFS= read -r m; do printf '%2d) %s\n' "$i" "$m"; i=$((i + 1)); done >&2
  printf 'Números separados por espacio (a = todos, vacío = salir): ' >&2
  read -r answer || answer=""
  [[ "$answer" == a ]] && { printf '%s\n' "${ALL_MODULES[@]}"; return 0; }
  for n in $answer; do
    [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#MODULES[@]} )) && echo "${MODULES[n - 1]}"
  done
  return 0
}

# Módulos instalados en esta máquina (local): `dot update` los vuelve a correr.
STATE_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/modules"

record_module() {
  mkdir -p "$(dirname "$STATE_FILE")"
  touch "$STATE_FILE"
  grep -qxF "$1" "$STATE_FILE" || printf '%s\n' "$1" >> "$STATE_FILE"
}

# Agrega el módulo y sus dependencias (antes que él) a ORDER, sin repetir.
ORDER=""
resolve() {
  local m="$1" d
  case " $ORDER " in *" $m "*) return 0 ;; esac
  [[ -f "$REPO_DIR/modules/$m.sh" ]] || die "Módulo desconocido: $m (usa --list)"
  for d in $(module deps "$m"); do resolve "$d"; done
  ORDER="$ORDER $m"
}

install_modules() {
  local m wanted=" $* "
  ORDER=""
  # Respeta el orden de MODULES aunque se pidan en otro orden.
  for m in "${MODULES[@]}"; do
    case "$wanted" in *" $m "*) resolve "$m" ;; esac
  done
  for m in "$@"; do resolve "$m"; done # valida nombres desconocidos

  log "Módulos a instalar:$ORDER"
  for m in $ORDER; do
    printf '\n'
    log "[$m] $(module desc "$m")"
    module install "$m" || die "Falló el módulo $m (puedes corregir y volver a correr)"
    record_module "$m"
    # Si base acaba de instalar Homebrew, los siguientes módulos ya lo ven.
    command -v brew >/dev/null 2>&1 || load_brew_env || true
  done
  printf '\n'
  log "Listo. Abre una terminal nueva o corre: exec zsh"
}

main() {
  command -v brew >/dev/null 2>&1 || load_brew_env || true

  case "${1:-}" in
    -h|--help) usage; return 0 ;;
    -l|--list) list_modules; return 0 ;;
    -a|--all)  install_modules "${ALL_MODULES[@]}"; return 0 ;;
    "") ;;
    -*) die "Opción desconocida: $1 (usa --help)" ;;
    *)  install_modules "$@"; return 0 ;;
  esac

  [[ -t 0 && -t 1 ]] || die "Sin terminal interactiva: pasa módulos o --all (usa --help)"

  log "Bootstrap ($OS/$(uname -m)) desde $REPO_DIR"
  # base trae Homebrew y fzf, que el menú necesita: va primero si falta.
  if ! module check base >/dev/null 2>&1; then
    log "Primero el módulo base (Homebrew, fzf, git...)"
    install_modules base
    unset BREW_INSTALLED
  fi

  local picked
  picked="$(choose_modules)"
  if [[ -z "$picked" ]]; then
    log "Nada seleccionado"
    return 0
  fi
  # shellcheck disable=SC2086 # una palabra por módulo
  install_modules $picked
}

# Solo corre main si se ejecuta directo (permite hacer `source` para pruebas).
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
