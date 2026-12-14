# shellcheck shell=bash disable=SC2034
DESC="Homebrew, git, jq, fzf, ripgrep, fd, mise, comandos dot y cheat (requerido)"
DEPS=""

is_installed() {
  command -v brew >/dev/null 2>&1 && brewfile_satisfied "$REPO_DIR/brew/base.Brewfile" &&
    is_linked "$REPO_DIR/bin/dot" "$HOME/.local/bin/dot" &&
    is_linked "$REPO_DIR/bin/cheat" "$HOME/.local/bin/cheat"
}

install_homebrew() {
  if command -v brew >/dev/null 2>&1 || load_brew_env; then
    ok "Homebrew ya instalado ($(brew --prefix))"
    return 0
  fi
  # El instalador en modo no interactivo no pide contraseña: la pedimos antes.
  log "Homebrew necesita sudo (también instala las Command Line Tools si faltan)"
  sudo -v
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew_env || die "Homebrew se instaló pero no se encontró el binario"
  ok "Homebrew instalado"
}

install() {
  install_homebrew
  brew_bundle "$REPO_DIR/brew/base.Brewfile"
  # Comando `dot` (~/.local/bin va en el PATH desde zsh/zshrc).
  link_file "$REPO_DIR/bin/dot" "$HOME/.local/bin/dot"
  # Lista de atajos (alt+shift+a, Ctrl+A ?).
  link_file "$REPO_DIR/bin/cheat" "$HOME/.local/bin/cheat"
}
