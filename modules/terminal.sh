# shellcheck shell=bash disable=SC2034
DESC="Ghostty, JetBrainsMono Nerd Font, tmux"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/terminal.Brewfile" &&
    is_linked "$REPO_DIR/ghostty/config" "$HOME/.config/ghostty/config" &&
    is_linked "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
}

install() {
  brew_bundle "$REPO_DIR/brew/terminal.Brewfile"
  link_file "$REPO_DIR/ghostty/config" "$HOME/.config/ghostty/config"
  link_file "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
}
