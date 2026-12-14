#!/usr/bin/env bash
# Corre una acción de un módulo en su propio proceso, para que `set -e` aplique
# completo y un módulo no contamine a los demás.
#   lib/run-module.sh <install|check|desc|deps> <módulo>
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_DIR
# shellcheck source=lib/common.sh
source "$REPO_DIR/lib/common.sh"

action="${1:?acción requerida}"
module="${2:?módulo requerido}"
file="$REPO_DIR/modules/$module.sh"
[[ -f "$file" ]] || die "Módulo desconocido: $module"

command -v brew >/dev/null 2>&1 || load_brew_env || true

DESC="" DEPS=""
# shellcheck source=/dev/null
source "$file"

case "$action" in
  install) install ;;
  check)   is_installed ;;
  desc)    printf '%s\n' "$DESC" ;;
  deps)    printf '%s\n' "$DEPS" ;;
  *)       die "Acción desconocida: $action" ;;
esac
