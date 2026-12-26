# shellcheck shell=bash disable=SC2034
DESC="Claude Code (instalador oficial) y su barra fanzine: cuenta, modelo, carpeta, contexto y uso"
DEPS="base"

STATUSLINE="$HOME/.local/bin/claude-statusline"

# Directorios de configuración: ~/.claude (cuenta principal) y ~/.claude-<alias> (las demás,
# creadas con `cuenta add`). Cada uno tiene su propio settings.json.
claude_config_dirs() {
  local d
  for d in "$HOME/.claude" "$HOME"/.claude-*; do
    [[ -d "$d" ]] && echo "$d"
  done
}

# has_statusline <dir>: su settings.json ya apunta a la barra.
has_statusline() {
  [[ -f "$1/settings.json" ]] &&
    [[ "$(jq -r '.statusLine.command // ""' "$1/settings.json" 2>/dev/null)" == "$STATUSLINE" ]]
}

is_installed() {
  command -v claude >/dev/null 2>&1 &&
    is_linked "$REPO_DIR/bin/claude-statusline" "$STATUSLINE" &&
    has_statusline "$HOME/.claude"
}

install_claude() {
  if command -v claude >/dev/null 2>&1; then
    ok "Claude Code ya instalado ($(claude --version 2>/dev/null | head -1))"
    return 0
  fi
  # Instalador nativo oficial (deja el binario en ~/.local/bin, que ya va en el PATH).
  log "Instalando Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash
  command -v claude >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/claude" ]] ||
    die "Claude Code no quedó en el PATH; abre otra terminal y vuelve a correr este módulo"
  ok "Claude Code instalado"
}

install() {
  install_claude
  link_file "$REPO_DIR/bin/claude-statusline" "$STATUSLINE"

  # statusLine en el settings.json de cada cuenta (solo esa clave; lo demás se respeta).
  mkdir -p "$HOME/.claude"
  local d tmp
  while IFS= read -r d; do
    if has_statusline "$d"; then
      ok "$d/settings.json ya usa la barra"
      continue
    fi
    [[ -f "$d/settings.json" ]] || echo '{}' >"$d/settings.json"
    tmp="$(mktemp)"
    jq --arg cmd "$STATUSLINE" '.statusLine = {type: "command", command: $cmd, padding: 0}' \
      "$d/settings.json" >"$tmp" && mv "$tmp" "$d/settings.json"
    ok "$d/settings.json → barra fanzine"
  done < <(claude_config_dirs)
}
