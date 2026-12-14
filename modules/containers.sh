# shellcheck shell=bash disable=SC2034
DESC="docker CLI, docker-compose, colima (sin Docker Desktop) y sbx"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/containers.Brewfile"
}

install() {
  # sbx viene de un tap de terceros (docker/tap): Homebrew pide confiar en él.
  if [[ "$(os_name)" == macos ]]; then
    brew tap docker/tap
    brew_trust cask docker/tap/sbx
  fi
  brew_bundle "$REPO_DIR/brew/containers.Brewfile"
  ok "Para levantar el runtime: colima start (o brew services start colima)"
}
