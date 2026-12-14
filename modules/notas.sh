# shellcheck shell=bash disable=SC2034
DESC="Notas rápidas en iCloud Drive/Notas: n (capturar, alt+shift+n) y notas (buscar)"
DEPS="base"

NOTES_DIR="$HOME/Library/Mobile Documents/com~apple~CloudDocs/Notas"

is_installed() {
  is_linked "$REPO_DIR/bin/n" "$HOME/.local/bin/n" &&
    is_linked "$REPO_DIR/bin/notas" "$HOME/.local/bin/notas" &&
    [[ -d "$NOTES_DIR" ]]
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "Las notas usan iCloud Drive: solo macOS"; return 0; }
  if [[ ! -d "$HOME/Library/Mobile Documents/com~apple~CloudDocs" ]]; then
    warn "iCloud Drive no está activo: Ajustes > [tu cuenta] > iCloud > iCloud Drive"
    return 0
  fi
  mkdir -p "$NOTES_DIR"
  ok "carpeta de notas: iCloud Drive/Notas"
  link_file "$REPO_DIR/bin/n"     "$HOME/.local/bin/n"
  link_file "$REPO_DIR/bin/notas" "$HOME/.local/bin/notas"
}
