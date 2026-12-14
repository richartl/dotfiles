#!/usr/bin/env bash
# Helpers compartidos por los scripts del repo. Se usa con `source`.

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m ✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m !\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m ✗\033[0m %s\n' "$*" >&2; exit 1; }

os_name() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux)  echo linux ;;
    *)      echo unknown ;;
  esac
}

# Carga brew en el PATH de este proceso si está instalado en alguna ruta conocida.
load_brew_env() {
  local candidate
  for candidate in \
    /opt/homebrew/bin/brew \
    /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew \
    "$HOME/.linuxbrew/bin/brew"; do
    if [[ -x "$candidate" ]]; then
      eval "$("$candidate" shellenv)"
      return 0
    fi
  done
  return 1
}

# link_file <origen> <destino>
# Crea un symlink. Si el destino ya existe y no apunta al origen, lo respalda.
link_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    ok "$dest ya enlazado"
    return 0
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup
    backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    warn "$dest existía; respaldado en $backup"
  fi

  ln -s "$src" "$dest"
  ok "$dest -> $src"
}

# ensure_block <archivo> <nombre> <contenido>
# Escribe un bloque delimitado por marcadores. Si ya existe lo reemplaza
# en su lugar (no duplica); si no existe, lo agrega al final.
ensure_block() {
  local file="$1" name="$2" content="$3"
  local begin="# >>> $name >>>" end="# <<< $name <<<"
  local block tmp
  block="$(printf '%s\n%s\n%s' "$begin" "$content" "$end")"
  touch "$file"
  tmp="$(mktemp)"

  if grep -qxF "$begin" "$file"; then
    # Reemplaza el bloque existente en la misma posición.
    BLOCK="$block" awk -v b="$begin" -v e="$end" '
      $0 == b { print ENVIRON["BLOCK"]; skip = 1; next }
      $0 == e { skip = 0; next }
      !skip   { print }
    ' "$file" > "$tmp"
  else
    { cat "$file"; [[ -s "$file" ]] && printf '\n'; printf '%s\n' "$block"; } > "$tmp"
  fi

  if cmp -s "$tmp" "$file"; then
    ok "$file sin cambios"
  else
    # cat > en lugar de mv para conservar permisos y symlinks del archivo.
    cat "$tmp" > "$file"
    ok "$file actualizado (bloque $name)"
  fi
  rm -f "$tmp"
}

# is_linked <origen> <destino>: el destino ya es un symlink al origen.
is_linked() {
  [[ -L "$2" && "$(readlink "$2")" == "$1" ]]
}

# brew_bundle <Brewfile>: instala lo que falte. No actualiza lo ya instalado
# (para eso: brew upgrade).
brew_bundle() {
  local file="$1"
  if HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle check --file="$file" >/dev/null 2>&1; then
    ok "$(basename "$file") ya satisfecho"
  else
    HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle install --file="$file"
  fi
}

# brew_trust <formula|cask> <usuario/tap/nombre>
# Homebrew no carga paquetes de taps de terceros hasta confiar en ellos.
brew_trust() {
  local kind="$1" name="$2"
  if brew trust --json v1 2>/dev/null | grep -qF "\"$name\""; then
    ok "$name ya es de confianza"
  else
    brew trust "--$kind" "$name"
    ok "$name marcado como de confianza"
  fi
}

# load_brew_installed: guarda en BREW_INSTALLED (exportada, así los procesos hijos
# no repiten `brew list`) los paquetes instalados, separados por espacios.
load_brew_installed() {
  [[ -n "${BREW_INSTALLED:-}" ]] && return 0
  command -v brew >/dev/null 2>&1 || return 0
  BREW_INSTALLED=" $({ brew list --formula -1; brew list --cask -1; } 2>/dev/null | tr '\n' ' ')"
  export BREW_INSTALLED
}

# brewfile_satisfied <Brewfile>: chequeo rápido (sin `brew bundle check`) de que
# todo lo del Brewfile está instalado. Lee `brew list` una sola vez por proceso.
brewfile_satisfied() {
  local file="$1" pattern='brew|cask' name
  command -v brew >/dev/null 2>&1 || return 1
  [[ "$(os_name)" == macos ]] || pattern='brew'
  load_brew_installed
  while read -r name; do
    [[ -z "$name" ]] && continue
    case "$BREW_INSTALLED" in *" $name "*) ;; *) return 1 ;; esac
  done < <(sed -nE "s/^[[:space:]]*($pattern)[[:space:]]+\"([^\"]+)\".*/\\2/p" "$file" | sed 's#.*/##')
}
