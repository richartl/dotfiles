# shellcheck shell=bash disable=SC2034
DESC="Neovim (LazyVim) con plugins fijados en lazy-lock.json"
DEPS="base git"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/nvim.Brewfile" &&
    is_linked "$REPO_DIR/nvim" "$HOME/.config/nvim"
}

install() {
  brew_bundle "$REPO_DIR/brew/nvim.Brewfile"
  link_file "$REPO_DIR/nvim" "$HOME/.config/nvim"

  # Instala los plugins en las versiones de lazy-lock.json (no lo modifica).
  log "Plugins de nvim (Lazy restore)"
  nvim --headless "+Lazy! restore" +qa
  ok "plugins de nvim listos"
}
