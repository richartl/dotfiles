# shellcheck shell=bash disable=SC2034
DESC="Extras: btop, htop, dust, duf, tldr, hyperfine, rclone, ffmpeg..."
DEPS="base"

is_installed() {
  brewfile_satisfied "$REPO_DIR/brew/cli.Brewfile"
}

install() {
  brew_bundle "$REPO_DIR/brew/cli.Brewfile"
}
