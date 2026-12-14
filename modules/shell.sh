# shellcheck shell=bash disable=SC2034
DESC="zsh (plugins, aliases), starship, zoxide, eza, bat, wd"
DEPS="base"

SHELL_BLOCK="[ -f \"$REPO_DIR/zsh/zshrc\" ] && source \"$REPO_DIR/zsh/zshrc\""

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/shell.Brewfile" &&
    is_linked "$REPO_DIR/starship/starship.toml" "$HOME/.config/starship.toml" &&
    is_linked "$REPO_DIR/bat" "$HOME/.config/bat" &&
    is_linked "$REPO_DIR/eza" "$HOME/.config/eza" &&
    [[ -d "$HOME/.local/wd/.git" ]] &&
    grep -qxF "$SHELL_BLOCK" "$HOME/.zshrc" 2>/dev/null
}

install() {
  brew_bundle "$REPO_DIR/brew/shell.Brewfile"

  link_file "$REPO_DIR/starship/starship.toml" "$HOME/.config/starship.toml"
  link_file "$REPO_DIR/bat"                    "$HOME/.config/bat"
  link_file "$REPO_DIR/eza"                    "$HOME/.config/eza"

  # bat solo ve temas nuevos después de reconstruir su caché.
  bat cache --build >/dev/null
  ok "caché de temas de bat reconstruida"

  if [[ -d "$HOME/.local/wd/.git" ]]; then
    ok "wd ya instalado"
  else
    mkdir -p "$HOME/.local"
    git clone --depth 1 https://github.com/mfaerevaag/wd.git "$HOME/.local/wd"
  fi

  ensure_block "$HOME/.zshrc" "devops-env" "$SHELL_BLOCK"
}
