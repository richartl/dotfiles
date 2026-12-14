# shellcheck shell=bash disable=SC2034
DESC="AeroSpace: tiling estilo i3 (alt+hjkl, workspaces 1-9) + bordes fanzine"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/aerospace.Brewfile" &&
    brew list --formula borders >/dev/null 2>&1 &&
    is_linked "$REPO_DIR/aerospace/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml" &&
    is_linked "$REPO_DIR/borders/bordersrc" "$HOME/.config/borders/bordersrc" &&
    is_linked "$REPO_DIR/bin/ventanita" "$HOME/.local/bin/ventanita"
}

# Bordes fanzine (JankyBorders). Compila desde código: si falla (p. ej. Xcode
# desactualizado) no tumba el módulo.
setup_borders() {
  if ! brew list --formula borders >/dev/null 2>&1; then
    brew install felixkratz/formulae/borders || return 1
  fi
  if brew services list 2>/dev/null | awk '$1 == "borders" { print $2 }' | grep -qx started; then
    ok "borders ya corre como servicio"
  else
    brew services start borders
  fi
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "AeroSpace solo existe en macOS"; return 0; }

  # Ambos vienen de taps de terceros (los autores de AeroSpace y JankyBorders).
  brew tap nikitabobko/tap
  brew tap felixkratz/formulae
  brew_trust cask    nikitabobko/tap/aerospace
  brew_trust formula felixkratz/formulae/borders
  brew_bundle "$REPO_DIR/brew/aerospace.Brewfile"

  # AeroSpace falla si encuentra config en ~/.aerospace.toml y en ~/.config a la vez.
  if [[ -e "$HOME/.aerospace.toml" ]]; then
    local backup
    backup="$HOME/.aerospace.toml.bak.$(date +%Y%m%d%H%M%S)"
    mv "$HOME/.aerospace.toml" "$backup"
    warn "$HOME/.aerospace.toml respaldado en $backup (se usa ~/.config/aerospace)"
  fi

  link_file "$REPO_DIR/aerospace/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml"
  link_file "$REPO_DIR/borders/bordersrc"        "$HOME/.config/borders/bordersrc"
  # Ventanas flotantes de alt+shift+a y alt+shift+n (~/.local/bin va en el PATH).
  link_file "$REPO_DIR/bin/ventanita"            "$HOME/.local/bin/ventanita"

  setup_borders || warn "borders no quedó instalado; AeroSpace funciona igual sin bordes"

  if pgrep -xq AeroSpace; then
    aerospace reload-config && ok "config de AeroSpace recargada"
  else
    open -a AeroSpace
    ok "AeroSpace iniciado (arranca solo al iniciar sesión)"
    warn "Dale permiso de Accesibilidad: Ajustes > Privacidad y seguridad > Accesibilidad > AeroSpace"
  fi
}
