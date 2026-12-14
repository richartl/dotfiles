# shellcheck shell=bash disable=SC2034
DESC="Apps: Raycast, Karabiner-Elements"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/apps.Brewfile"
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "apps solo aplica en macOS"; return 0; }
  brew_bundle "$REPO_DIR/brew/apps.Brewfile"
}
