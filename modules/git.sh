# shellcheck shell=bash disable=SC2034
DESC="gh, lazygit y colores fanzine para git"
DEPS="base"

GIT_INCLUDE="$REPO_DIR/git/fanzine.gitconfig"

has_git_include() {
  git config --global --get-all include.path 2>/dev/null | grep -qxF "$GIT_INCLUDE"
}

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/git.Brewfile" &&
    is_linked "$REPO_DIR/lazygit" "$HOME/.config/lazygit" &&
    has_git_include
}

install() {
  brew_bundle "$REPO_DIR/brew/git.Brewfile"
  link_file "$REPO_DIR/lazygit" "$HOME/.config/lazygit"

  # Solo agrega un include: la identidad y el resto de ~/.gitconfig quedan locales.
  if has_git_include; then
    ok "$HOME/.gitconfig ya incluye $GIT_INCLUDE"
  else
    git config --global --add include.path "$GIT_INCLUDE"
    ok "$HOME/.gitconfig ahora incluye $GIT_INCLUDE"
  fi

  if ! git config --global user.email >/dev/null; then
    warn "git no tiene identidad: git config --global user.name/user.email"
  fi
  if ! gh auth status >/dev/null 2>&1; then
    warn "gh sin sesión: corre 'gh auth login'"
  fi
}
