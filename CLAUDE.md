# CLAUDE.md

Repo para tener un entorno DevOps reproducible en macOS (Apple Silicon e Intel) y,
opcionalmente, Linux. En una máquina nueva: clonar y correr `./bootstrap.sh`.

## Estructura

- `install.sh`: arranque de una Mac nueva con un solo `curl`: Command Line Tools, clone por
  HTTPS y `bootstrap.sh --all`. No depende de nada del repo (corre antes del clone).
- `bootstrap.sh`: punto de entrada. Menú (fzf, o numerado sin fzf) para escoger módulos;
  también `--list`, `--all` y `./bootstrap.sh <módulo>...`. Resuelve dependencias y corre
  cada módulo en su propio proceso con `lib/run-module.sh`. Debe funcionar con bash 3.2.
- `bin/dot`: comando global (`~/.local/bin/dot`): `update`, `doctor`, `install`, `list`, `edit`,
  `mac off|on` (Mac normal: apaga AeroSpace, sketchybar y borders y muestra el menú; `alt+shift+esc`).
  Los módulos de cada máquina se registran en `~/.config/dotfiles/modules` (local).
- `bin/tmux-sessionizer`: abrir proyectos (repos de `~/Developer`) como sesiones de tmux.
  Enlazado por el módulo terminal; `Ctrl+A f` en tmux y `Ctrl-f` en zsh.
- `cheat/atajos.txt` + `bin/cheat`: lista de atajos (`alt+shift+a`, `Ctrl+A ?`). Al agregar o
  cambiar un atajo en cualquier config, actualizar también esta lista.
- `bin/n` + `bin/notas` (módulo notas): notas rápidas en iCloud Drive/Notas (nunca en el repo).
- `bin/ventanita`: ventana flotante de Ghostty, centrada en el monitor actual, con un comando
  (`alt+shift+a` cheat, `alt+shift+n` n, `alt+shift+s` notas); la flota por window-id. Módulo
  aerospace. Si cambias la fuente de Ghostty, revisa ahí las medidas por celda.
- `bin/claude-statusline` (módulo claude): barra de estado de Claude Code (cuenta, modelo,
  carpeta, contexto, límites de uso). Las cuentas van una por `CLAUDE_CONFIG_DIR`: `~/.claude`
  es la principal (nunca pongas la variable apuntando ahí: rompe el login) y `~/.claude-<alias>`
  las demás; se cambian con la función `cuenta` de `zsh/zshrc` y el alias se ve en starship.
- `modules/<nombre>.sh`: un módulo = `DESC`, `DEPS`, `is_installed()` (rápido, sin red) e
  `install()` (idempotente). Para agregar uno, súmalo también a `MODULES` en `bootstrap.sh`.
- `lib/common.sh`: helpers (`log`, `link_file`, `ensure_block`, `load_brew_env`, `is_linked`,
  `brew_bundle`, `brewfile_satisfied`, `brew_trust`).
- `brew/<módulo>.Brewfile`: utilidades sin versión importante y apps de cada módulo (casks
  dentro de `if OS.mac?`). `brew_bundle` no actualiza lo ya instalado. Los taps de terceros
  necesitan `brew_trust` en el módulo. Si un módulo instala una fórmula fuera del Brewfile,
  declararla ahí con `# aparte: <fórmula>` para que `dot doctor` no la marque como extra.
- `mise/config.toml`: herramientas con versión. Enlazado a `~/.config/mise/config.toml`.
- `zsh/zshrc`: config portable de zsh (brew, mise, plugins, aliases, funciones). `~/.zshrc`
  sigue siendo un archivo local que solo la carga desde el bloque `devops-env`. Lo
  específico de cada máquina va en `~/.zshrc`, fuera del bloque, nunca en el repo.
- Dotfiles enlazados con symlink:
  - `nvim/` → `~/.config/nvim` (lazy.nvim; `lazy-lock.json` se versiona)
  - `tmux/tmux.conf` → `~/.tmux.conf`
  - `starship/starship.toml` → `~/.config/starship.toml`
  - `ghostty/config` → `~/.config/ghostty/config`
  - `bat/` → `~/.config/bat` (tema en `bat/themes/`; requiere `bat cache --build`)
  - `eza/` → `~/.config/eza` (`theme.yml`; necesita `EZA_CONFIG_DIR` en macOS)
  - `lazygit/` → `~/.config/lazygit` (necesita `LG_CONFIG_FILE` en macOS; lazygit puede
    reescribir `config.yml` al migrar opciones de una versión a otra, así que revisa su diff)
  - `aerospace/aerospace.toml` → `~/.config/aerospace/aerospace.toml` (tiling estilo i3)
  - `borders/bordersrc` → `~/.config/borders/bordersrc` (JankyBorders, corre con `brew services`)
  - `sketchybar/` → `~/.config/sketchybar` (barra con workspaces de AeroSpace; colores en
    `sketchybar/colors.sh`; corre con `brew services`)
- `ssh/config`: config SSH genérica (agente de 1Password, `Include ~/.ssh/config.d/*`). El
  repo es público: nunca agregar ahí hosts, IPs, usuarios ni llaves. Los hosts viven en el
  documento `ssh-hosts` de 1Password (→ `~/.ssh/config.d/hosts`) y lo propio de una máquina
  en `~/.ssh/config.d/local`. `~/.ssh/config` es local y carga el repo con el bloque `ssh-env`.
- `git/redhat.gitconfig`: perfil de trabajo, activado con `includeIf "gitdir:~/Developer/redhat/"`
  en `~/.gitconfig`. Reescribe las URLs de GitHub a `github.com-redhat`. El correo de trabajo va
  en `~/.config/git/redhat-identity.gitconfig`, nunca en el repo.
- `git/fanzine.gitconfig`: solo colores de git. Bootstrap lo agrega a `~/.gitconfig` con
  `include.path`. Nunca versionar `~/.gitconfig` completo, porque contiene nombre, correo y
  configuración de cada máquina.
- Estilo visual "fanzine": tmux, nvim (`nvim/colors/fanzine.lua`), ghostty, starship, fzf
  (en `zsh/zshrc`), bat, eza, git, lazygit, borders y sketchybar comparten una misma paleta.
  Al cambiar un color o agregar una herramienta con colores, mantenerla en esa paleta.
- `docker/`: imagen "toolbox" opcional y wrapper `devops-run` (secundario: CI o máquinas ajenas).
- `legacy/`: dotfiles viejos de Linux/i3. No se usan en el bootstrap.

## Convenciones

- Todo script debe ser idempotente y seguro de correr varias veces.
  Para archivos del usuario usar `link_file` (respalda antes de reemplazar) y
  `ensure_block` (bloques con marcadores, nunca `echo >>` a ciegas).
- Nunca guardar secretos ni credenciales en el repo (`~/.aws`, `~/.kube`, `~/.ssh`, `.env`,
  tfvars, tfstate, etc. se quedan fuera).
- Al agregar una herramienta:
  1. Si tiene versión relevante → `mise/config.toml`; si no → el `brew/<módulo>.Brewfile`
     que corresponda (o un módulo nuevo).
  2. Si aplica, también en `docker/Dockerfile`.
  3. Documentarla en la tabla del `README.md`.
- Preferir versiones `latest` en el config global, salvo que el usuario pida fijar una.
- Antes de cambios grandes, proponer el plan y esperar confirmación.
- En `zsh/zshrc`, cargar cada herramienta o plugin solo si existe y no fijar rutas como
  `/opt/homebrew` o `/Users/<usuario>` (usar `$HOMEBREW_PREFIX` y `$HOME`).
- Validar scripts con `shellcheck` y probar sintaxis con `bash -n` (`zsh -n` para `zsh/zshrc`).
- Mensajes de commit cortos en español.
