# shellcheck shell=bash disable=SC2034
DESC="SSH con 1Password: agente con Touch ID, hosts y llaves públicas desde 1Password"
DEPS="base"

OP_AGENT_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
# Documento de 1Password con los Host privados (alias de GitHub, servidores).
OP_HOSTS_DOC="ssh-hosts"
SSH_BLOCK="Match all
Include $REPO_DIR/ssh/config"

is_installed() {
  command -v op >/dev/null 2>&1 &&
    [[ -S "$OP_AGENT_SOCK" ]] &&
    [[ -s "$HOME/.ssh/config.d/hosts" ]] &&
    grep -qxF "Include $REPO_DIR/ssh/config" "$HOME/.ssh/config" 2>/dev/null
}

install_1password() {
  if [[ -d /Applications/1Password.app ]]; then
    ok "1Password ya instalado"
  else
    brew install --cask 1password
  fi
  brew_bundle "$REPO_DIR/brew/ssh.Brewfile"
}

# Verifica lo que solo se puede hacer a mano en la app de 1Password.
check_1password() {
  local missing=0
  if [[ -S "$OP_AGENT_SOCK" ]]; then
    ok "agente SSH de 1Password activo"
  else
    warn "Activa el agente: 1Password > Ajustes > Desarrollador > Usar el agente SSH"
    missing=1
  fi
  if op whoami >/dev/null 2>&1 || op vault list >/dev/null 2>&1; then
    ok "op conectado a 1Password"
  else
    warn "Conecta el CLI: 1Password > Ajustes > Desarrollador > Integrar con 1Password CLI"
    missing=1
  fi
  return "$missing"
}

# Baja de 1Password el documento de hosts y las llaves públicas de cada item
# "SSH Key" (como ~/.ssh/<título>.pub, que es lo que usan los IdentityFile).
fetch_from_1password() {
  mkdir -p "$HOME/.ssh/config.d"
  chmod 700 "$HOME/.ssh"

  local tmp
  tmp="$(mktemp)"
  if op document get "$OP_HOSTS_DOC" --out-file "$tmp" --force >/dev/null; then
    if cmp -s "$tmp" "$HOME/.ssh/config.d/hosts"; then
      ok "$HOME/.ssh/config.d/hosts sin cambios"
    else
      [[ -f "$HOME/.ssh/config.d/hosts" ]] &&
        cp "$HOME/.ssh/config.d/hosts" "$HOME/.ssh/hosts.bak.$(date +%Y%m%d%H%M%S)" # fuera de config.d: ssh carga todo lo que hay ahí
      cat "$tmp" > "$HOME/.ssh/config.d/hosts"
      chmod 600 "$HOME/.ssh/config.d/hosts"
      ok "$HOME/.ssh/config.d/hosts actualizado desde 1Password"
    fi
  else
    warn "No encontré el documento \"$OP_HOSTS_DOC\" en 1Password"
  fi
  rm -f "$tmp"

  local id title pub
  while IFS=$'\t' read -r id title; do
    [[ -n "$id" ]] || continue
    pub="$HOME/.ssh/$title.pub"
    if op item get "$id" --fields "label=public key" --reveal 2>/dev/null > "$pub.tmp" && [[ -s "$pub.tmp" ]]; then
      if cmp -s "$pub.tmp" "$pub"; then
        rm -f "$pub.tmp"
      else
        mv "$pub.tmp" "$pub"
        ok "$pub actualizada desde 1Password"
      fi
      chmod 644 "$pub"
    else
      rm -f "$pub.tmp"
      warn "No pude leer la llave pública de \"$title\""
    fi
  done < <(op item list --categories "SSH Key" --format json |
    jq -r '.[] | [.id, .title] | @tsv')
}

install() {
  [[ "$(os_name)" == macos ]] || { warn "El módulo ssh solo está hecho para macOS"; return 0; }

  install_1password

  mkdir -p "$HOME/.ssh"
  touch "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
  # `Match all` hace que el Include aplique a todos los hosts aunque el bloque
  # quede después de otro `Host` en ~/.ssh/config.
  ensure_block "$HOME/.ssh/config" "ssh-env" "$SSH_BLOCK"

  if check_1password; then
    fetch_from_1password
  else
    warn "Cuando termines esos pasos en 1Password, vuelve a correr: ./bootstrap.sh ssh"
    return 0
  fi

  test_github_aliases
}

# En una Mac nueva el repo se clona por HTTPS (todavía no hay llave). En cuanto GitHub
# acepta el alias personal, el remote pasa a SSH para que cheat add y dot puedan hacer push.
switch_repo_remote() {
  local alias="$1" url path
  url="$(git -C "$REPO_DIR" remote get-url origin 2>/dev/null || true)"
  [[ "$url" == https://github.com/* ]] || return 0
  path="${url#https://github.com/}"
  git -C "$REPO_DIR" remote set-url origin "git@$alias:$path"
  ok "remote del repo: git@$alias:$path (antes HTTPS)"
}

# Prueba cada alias de ~/.ssh/config.d/hosts que apunte a github.com.
test_github_aliases() {
  local alias who
  while read -r alias; do
    # Sin -q: grep -q corta el pipe y, con pipefail, ssh -G "falla" por SIGPIPE.
    ssh -G "$alias" 2>/dev/null | grep -x 'hostname github.com' >/dev/null || continue
    # GitHub cierra con código 1 aun cuando autentica (no da shell): `|| true` para
    # que set -e no tumbe el módulo; el resultado se lee del texto "Hi <usuario>!".
    who="$(ssh -n -T -o BatchMode=yes -o ConnectTimeout=10 "git@$alias" 2>&1 |
      sed -n 's/^Hi \([^!]*\)!.*/\1/p' || true)"
    if [[ -n "$who" ]]; then
      ok "$alias: GitHub te reconoce como $who"
      [[ "$alias" == github.com-me ]] && switch_repo_remote "$alias"
    else
      warn "$alias: GitHub no aceptó la llave (prueba: ssh -T git@$alias)"
    fi
  done < <(awk 'tolower($1) == "host" { for (i = 2; i <= NF; i++) print $i }' \
    "$HOME/.ssh/config.d/hosts" 2>/dev/null)
}
