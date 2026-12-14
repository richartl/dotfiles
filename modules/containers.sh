# shellcheck shell=bash disable=SC2034
DESC="docker CLI, docker-compose y colima (sin Docker Desktop)"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/containers.Brewfile"
}

install() {
  brew_bundle "$REPO_DIR/brew/containers.Brewfile"
  ok "Para levantar el runtime: colima start (o brew services start colima)"
}
