# shellcheck shell=bash disable=SC2034
DESC="mise: terraform, aws-cli, kubectl, helm, node, ansible; psql, yq, oc, Claude Code"
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/devops.Brewfile" &&
    is_linked "$REPO_DIR/mise/config.toml" "$HOME/.config/mise/config.toml" &&
    [[ -z "$(mise ls --missing 2>/dev/null)" ]]
}

install() {
  brew_bundle "$REPO_DIR/brew/devops.Brewfile"
  link_file "$REPO_DIR/mise/config.toml" "$HOME/.config/mise/config.toml"

  log "mise install"
  MISE_YES=1 mise install
}
