# shellcheck shell=bash disable=SC2034
DESC="Ghostty, JetBrainsMono Nerd Font, tmux y tmux-sessionizer (abrir proyectos)"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/terminal.Brewfile" &&
    is_linked "$REPO_DIR/ghostty/config" "$HOME/.config/ghostty/config" &&
    is_linked "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf" &&
    is_linked "$REPO_DIR/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
}

install() {
  brew_bundle "$REPO_DIR/brew/terminal.Brewfile"
  link_file "$REPO_DIR/ghostty/config" "$HOME/.config/ghostty/config"
  link_file "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
  # Ctrl+A f en tmux / Ctrl-f en zsh: abrir proyectos.
  link_file "$REPO_DIR/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
}
