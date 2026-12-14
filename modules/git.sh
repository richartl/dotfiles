# shellcheck shell=bash disable=SC2034
DESC="gh, lazygit, colores fanzine y perfil de trabajo por carpeta (~/Developer/redhat)"
DEPS="base"

GIT_INCLUDE="$REPO_DIR/git/fanzine.gitconfig"

# Perfil por carpeta: dentro de WORK_DIR git usa la llave y el correo del trabajo.
# shellcheck disable=SC2088 # git expande ~ en includeIf; no expandir aquí
WORK_DIR="~/Developer/redhat/"
WORK_PROFILE="$REPO_DIR/git/redhat.gitconfig"
WORK_IDENTITY="$HOME/.config/git/redhat-identity.gitconfig"

has_git_include() {
  git config --global --get-all include.path 2>/dev/null | grep -qxF "$GIT_INCLUDE"
}

has_work_profile() {
  [[ "$(git config --global --get "includeIf.gitdir:$WORK_DIR.path" 2>/dev/null)" == "$WORK_PROFILE" ]]
}

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/git.Brewfile" &&
    is_linked "$REPO_DIR/lazygit" "$HOME/.config/lazygit" &&
    has_git_include &&
    has_work_profile &&
    [[ -n "$(git config -f "$WORK_IDENTITY" user.email 2>/dev/null)" ]]
}

setup_work_profile() {
  if has_work_profile; then
    ok "perfil de trabajo activo en $WORK_DIR"
  else
    git config --global "includeIf.gitdir:$WORK_DIR.path" "$WORK_PROFILE"
    ok "perfil de trabajo activado en $WORK_DIR"
  fi
  mkdir -p "$HOME/Developer/redhat"

  local email
  email="$(git config -f "$WORK_IDENTITY" user.email 2>/dev/null || true)"
  if [[ -n "$email" ]]; then
    ok "correo de trabajo: $email"
    return 0
  fi
  if [[ -t 0 ]]; then
    printf 'Correo para commits en %s (vacío = omitir): ' "$WORK_DIR" >&2
    read -r email || email=""
  fi
  if [[ -n "$email" ]]; then
    mkdir -p "$(dirname "$WORK_IDENTITY")"
    git config -f "$WORK_IDENTITY" user.email "$email"
    ok "correo de trabajo guardado en $WORK_IDENTITY"
  else
    warn "Sin correo de trabajo: git config -f $WORK_IDENTITY user.email <correo>"
  fi
}

install() {
  brew_bundle "$REPO_DIR/brew/git.Brewfile"
  link_file "$REPO_DIR/lazygit" "$HOME/.config/lazygit"

  # Solo agrega includes: la identidad y el resto de ~/.gitconfig quedan locales.
  if has_git_include; then
    ok "$HOME/.gitconfig ya incluye $GIT_INCLUDE"
  else
    git config --global --add include.path "$GIT_INCLUDE"
    ok "$HOME/.gitconfig ahora incluye $GIT_INCLUDE"
  fi

  setup_work_profile

  if ! git config --global user.email >/dev/null; then
    warn "git no tiene identidad: git config --global user.name/user.email"
  fi
  if ! gh auth status >/dev/null 2>&1; then
    warn "gh sin sesión: corre 'gh auth login'"
  fi
}
