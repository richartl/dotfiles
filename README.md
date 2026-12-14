# Entorno DevOps

Entorno reproducible para macOS (Apple Silicon e Intel) y, opcionalmente, Linux.

## Instalación

En una Mac nueva:

```sh
xcode-select --install            # trae git
git clone https://github.com/richartl/dotfiles.git ~/Developer/personal/dotfiles
cd ~/Developer/personal/dotfiles
./bootstrap.sh
exec zsh
```

El clone va por HTTPS porque la llave SSH todavía no existe. Después puedes cambiar el remote:
`git remote set-url origin git@github.com-me:richartl/dotfiles.git`.

`./bootstrap.sh` instala primero el módulo `base` (Homebrew, fzf, git…) y luego abre un menú
para escoger qué más instalar (TAB marca, ENTER instala). Sin fzf cae a un menú numerado.

```sh
./bootstrap.sh                  # menú
./bootstrap.sh --list           # módulos y si ya están instalados (✓ / ·)
./bootstrap.sh aerospace nvim   # solo esos (sus dependencias se agregan solas)
./bootstrap.sh --all            # todo menos work
```

Puedes correrlo las veces que quieras: solo instala o enlaza lo que falte. No actualiza lo que
ya está instalado (para eso, `brew upgrade` y `mise upgrade`).

### Módulos

| Módulo | Qué instala | Depende de |
|---|---|---|
| `base` | Homebrew, git, curl, jq, fzf, ripgrep, fd, shellcheck, mise | — |
| `shell` | plugins de zsh, starship, zoxide, eza, bat, wd y el bloque `devops-env` en `~/.zshrc` | base |
| `terminal` | Ghostty, JetBrainsMono Nerd Font, tmux | base |
| `git` | gh, lazygit, colores fanzine de git | base |
| `nvim` | Neovim (LazyVim), lua-language-server, stylua; restaura plugins de `lazy-lock.json` | base, git |
| `devops` | mise (`mise/config.toml`) + psql, yq, httpie | base |
| `containers` | docker CLI, docker-compose, colima | base |
| `cli` | btop, htop, dust, duf, entr, hyperfine, tldr, watch, wget, rclone, ffmpeg, imagemagick | base |
| `aerospace` | AeroSpace (tiling estilo i3) + bordes fanzine con JankyBorders | base |
| `apps` | Raycast, Karabiner-Elements | base |
| `macos` | `defaults` para AeroSpace (Mission Control agrupado, Spaces compartidos entre pantallas) y Finder | — |
| `work` | gcloud, session-manager-plugin, sqlcl, openjdk, oc, cloud-sql-proxy (no entra en `--all`) | base |

Cada módulo es `modules/<nombre>.sh` (con `DESC`, `DEPS`, `is_installed` e `install`) y sus
paquetes van en `brew/<nombre>.Brewfile`. Para agregar uno, crea ambos y agrégalo a `MODULES` en
`bootstrap.sh`.

Si un destino ya existía como archivo real, se respalda como `<archivo>.bak.<fecha>` antes de
enlazarlo.

### AeroSpace

Atajos (estilo i3, con `alt`): `hjkl` foco, `shift+hjkl` mover, `1-9` workspace,
`shift+1-9` mandar ventana, `ctrl+h/l` otro monitor, `/` orientación, `f` fullscreen,
`shift+space` flotante, `r` modo resize, `tab` workspace anterior, `shift+c` recargar.
Los workspaces 1–4 van al DELL P2722H y 5–9 al DELL S2725H. Si esos monitores no están, todo
cae en la pantalla principal.

La primera vez, macOS pide permiso de Accesibilidad para AeroSpace. `spans-displays` (módulo
`macos`) aplica después de cerrar sesión. `borders` compila desde código y necesita Xcode o
las Command Line Tools al día. Si falla, AeroSpace funciona igual, sin bordes.

## Dotfiles

| Repo | Destino | Notas |
|---|---|---|
| `zsh/zshrc` | cargado desde `~/.zshrc` | `~/.zshrc` queda local, para lo propio de cada máquina |
| `nvim/` | `~/.config/nvim` | lazy.nvim; `lazy-lock.json` versionado |
| `tmux/tmux.conf` | `~/.tmux.conf` | prefijo `C-a` |
| `starship/starship.toml` | `~/.config/starship.toml` | |
| `ghostty/config` | `~/.config/ghostty/config` | JetBrainsMono Nerd Font |
| `bat/` | `~/.config/bat` | tema `fanzine`; bootstrap corre `bat cache --build` |
| `eza/` | `~/.config/eza` | `theme.yml`; `zsh/zshrc` exporta `EZA_CONFIG_DIR` |
| `git/fanzine.gitconfig` | incluido desde `~/.gitconfig` | solo colores; tu identidad queda local |
| `lazygit/` | `~/.config/lazygit` | `zsh/zshrc` exporta `LG_CONFIG_FILE` |
| `aerospace/aerospace.toml` | `~/.config/aerospace/aerospace.toml` | tiling estilo i3 |
| `borders/bordersrc` | `~/.config/borders/bordersrc` | borde rosa en la ventana con foco; `brew services` |

Todo usa la misma paleta "fanzine" (tinta `#0b0b0b`, papel `#efe9dc`, rosa `#ff2a6d`,
ácido `#f7e600`, sangre `#e10600`, xerox `#2de2e6`). Si cambias un color, cámbialo en todos.

Como son symlinks, editar `~/.tmux.conf` o la config de nvim cambia el repo directamente.
Solo falta hacer commit.

`~/.zshrc` no se versiona. Lo que agregan instaladores (Docker Desktop, gcloud, etc.) o lo que
es propio de una máquina va ahí, fuera del bloque `devops-env`.

## Herramientas

| Herramienta | Fuente | Versión | Notas |
|---|---|---|---|
| terraform | mise | latest | |
| aws-cli | mise | latest | |
| kubectl | mise | latest | |
| helm | mise | latest | |
| node | mise | lts | respeta `.nvmrc` / `.node-version` |
| ansible | mise (`pipx:ansible-core`) | latest | incluye las colecciones `ansible` y `boto3` |
| uv | mise | latest | backend para herramientas de Python |
| Utilidades y apps | `brew/<módulo>.Brewfile` | — | ver la tabla de módulos |

## Agregar una herramienta

- **Con versión relevante** (CLIs de nube, IaC, k8s, runtimes):
  ```sh
  mise use -g <herramienta>@latest   # escribe en mise/config.toml por el symlink
  ```
  Para buscar el nombre: `mise registry | grep <nombre>`.
- **Sin versión relevante** (utilidades, apps): agrégala al `brew/<módulo>.Brewfile` que
  corresponda y corre `./bootstrap.sh <módulo>`. Si viene de un tap de terceros, el módulo
  debe llamar `brew_trust` antes (Homebrew no los carga sin eso).
- Si aplica, agrégala también a `docker/Dockerfile`.
- Agrégala a la tabla de arriba.

## Fijar versiones por proyecto

Dentro del proyecto:

```sh
mise use terraform@1.9.8 kubectl@1.31 node@22
```

Esto crea un `mise.toml` en el proyecto, que conviene versionar. Al entrar al directorio, mise
cambia de versión solo, y fuera de él vuelve a las del config global. mise también lee
`.nvmrc`, `.node-version` y `.tool-versions`. Para overrides personales sin commitear, usa
`mise.local.toml`.

## Docker (opcional)

`docker/` tendrá una imagen "toolbox" con las mismas herramientas y el wrapper `devops-run`,
para CI o máquinas ajenas. Pendiente.
