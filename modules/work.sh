# shellcheck shell=bash disable=SC2034
DESC="Trabajo: gcloud, session-manager, sqlcl, cloud-sql-proxy"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/work.Brewfile"
}

install() {
  brew_bundle "$REPO_DIR/brew/work.Brewfile"
}
