#!/bin/bash
# install.sh: arranque de una Mac nueva con un solo comando (sin git ni Homebrew):
#
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/richartl/dotfiles/master/install.sh)"
#
# Instala las Command Line Tools si faltan (acepta el diálogo de Apple y espera), clona
# el repo por HTTPS en ~/Developer/personal/dotfiles y corre ./bootstrap.sh --all.
# Para escoger módulos: ... install.sh)" install aerospace nvim
# Idempotente: en un repo ya clonado solo hace pull y vuelve a correr bootstrap.
# Va con `bash -c` y no con `curl | bash` para que Homebrew y el menú lean del teclado.
# Compatible con el bash 3.2 de macOS.
set -euo pipefail

REPO_URL="https://github.com/richartl/dotfiles.git"
DEST="$HOME/Developer/personal/dotfiles"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m ✗\033[0m %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == Darwin ]] || die "install.sh es para macOS; en Linux clona el repo y corre ./bootstrap.sh"

# Command Line Tools: traen git. `xcode-select --install` abre el diálogo de Apple;
# se espera hasta que git exista de verdad (el shim de /usr/bin/git no cuenta).
clt_git() { [[ -x /Library/Developer/CommandLineTools/usr/bin/git || -x /Applications/Xcode.app/Contents/Developer/usr/bin/git ]]; }
if ! clt_git; then
  log "Instalando las Command Line Tools de Apple (acepta el diálogo)"
  xcode-select --install >/dev/null 2>&1 || true
  until clt_git; do sleep 10; done
  log "Command Line Tools listas"
fi

if [[ -d "$DEST/.git" ]]; then
  log "Repo ya clonado en $DEST"
  if [[ -n "$(git -C "$DEST" status --porcelain)" ]]; then
    log "Tiene cambios sin commit: no hago pull"
  else
    git -C "$DEST" pull --ff-only --quiet || log "git pull falló; sigo con lo que hay"
  fi
else
  log "Clonando el repo en $DEST"
  mkdir -p "$(dirname "$DEST")"
  git clone "$REPO_URL" "$DEST"
fi

cd "$DEST"
if [[ $# -gt 0 ]]; then
  exec ./bootstrap.sh "$@"
else
  exec ./bootstrap.sh --all
fi
