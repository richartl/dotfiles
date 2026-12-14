# shellcheck shell=bash disable=SC2034
DESC="SketchyBar: barra fanzine con workspaces de AeroSpace (oculta el menú de macOS)"
DEPS="aerospace terminal"

menu_bar_hidden() {
  [[ "$(defaults read NSGlobalDomain _HIHideMenuBar 2>/dev/null)" == 1 ]]
}

# Fondo sólido en el menú de macOS ("Mostrar fondo de la barra de menús"). Sin él,
# el menú es transparente y al aparecer se ve encimado sobre la barra.
menu_bar_has_background() {
  [[ "$(defaults read NSGlobalDomain SLSMenuBarUseBlurredAppearance 2>/dev/null)" == 1 ]]
}

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/sketchybar.Brewfile" &&
    is_linked "$REPO_DIR/sketchybar" "$HOME/.config/sketchybar" &&
    menu_bar_hidden &&
    menu_bar_has_background
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "SketchyBar solo existe en macOS"; return 0; }

  brew tap felixkratz/formulae
  brew_trust formula felixkratz/formulae/sketchybar
  brew_bundle "$REPO_DIR/brew/sketchybar.Brewfile"

  link_file "$REPO_DIR/sketchybar" "$HOME/.config/sketchybar"

  # restart y no `sketchybar --reload`: si SketchyBar arrancó antes de que existiera
  # ~/.config/sketchybar, --reload no carga la config nueva.
  brew services restart sketchybar

  # La barra ocupa el lugar del menú de macOS: el menú se oculta y aparece al
  # llevar el mouse arriba. System Events lo aplica sin cerrar sesión.
  if menu_bar_hidden; then
    ok "menú de macOS ya se oculta solo"
  elif osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true' >/dev/null; then
    ok "menú de macOS ahora se oculta solo"
  else
    warn "No pude ocultar el menú: Ajustes > Centro de control > Ocultar la barra de menús automáticamente"
  fi

  if menu_bar_has_background; then
    ok "menú de macOS ya tiene fondo"
  else
    defaults write NSGlobalDomain SLSMenuBarUseBlurredAppearance -bool true
    ok "menú de macOS con fondo"
    warn "Si el menú sigue transparente, cierra sesión (o actívalo en Ajustes > Barra de menús)"
  fi
}
