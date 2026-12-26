# Entorno DevOps

Entorno reproducible para macOS (Apple Silicon e Intel) y, opcionalmente, Linux.

## Instalación

### Antes de empezar (a mano, una sola vez)

Lo que ningún script puede hacer por ti en una Mac nueva:

1. Inicia sesión en iCloud y activa iCloud Drive (Ajustes > tu cuenta > iCloud). Lo usa el
   módulo `notas`.
2. Instala 1Password (App Store o 1password.com), inicia sesión y en 1Password > Ajustes >
   Desarrollador activa "Usar el agente SSH" e "Integrar con 1Password CLI". Si lo saltas, el
   módulo `ssh` instala el CLI, avisa y te pide volver a correrlo.
3. No hace falta Xcode completo: las Command Line Tools bastan, incluso para compilar borders.

### Instalar

Un solo comando en la Terminal de la Mac nueva:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/richartl/dotfiles/master/install.sh)"
```

`install.sh` instala las Command Line Tools si faltan (acepta el diálogo de Apple; espera solo),
clona el repo por HTTPS en `~/Developer/personal/dotfiles` y corre `./bootstrap.sh --all`. Al
terminar, `exec zsh`. Para escoger módulos en vez de todo, agrega sus nombres al final:
`... install.sh)" install aerospace nvim`. Es idempotente: en una Mac que ya lo tiene, hace pull
y completa lo que falte.

A mano es lo mismo en cuatro pasos:

```sh
xcode-select --install
git clone https://github.com/richartl/dotfiles.git ~/Developer/personal/dotfiles
cd ~/Developer/personal/dotfiles && ./bootstrap.sh --all
```

Durante la corrida te va a pedir:

- La contraseña de tu usuario, para instalar Homebrew.
- Permiso de Accesibilidad para AeroSpace y para Karabiner (Ajustes > Privacidad y seguridad >
  Accesibilidad). Sin el de AeroSpace no maneja ventanas ni atajos.
- Con el módulo `git`, el correo del trabajo por si usas `~/Developer/redhat/`. Queda local.

### Después

`dot doctor` dice qué quedó pendiente. El remote del repo pasa solo de HTTPS a
`git@github.com-me:…` en cuanto el módulo `ssh` comprueba que GitHub acepta la llave de
1Password, para que `cheat add` y `dot` puedan hacer push.

Si el menú de macOS sigue transparente detrás de la barra, cierra sesión y vuelve a entrar. En la
Mac del trabajo, además, `dot install work` (gcloud, sqlcl…; no entra en `--all`).

### Módulos sueltos (`bootstrap.sh`)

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

### Comando `dot`

El módulo `base` enlaza `bin/dot` a `~/.local/bin/dot`, así que funciona desde cualquier carpeta
(con autocompletado de subcomandos y módulos en zsh):

```sh
dot                    # menú de módulos
dot install nvim       # instalar módulos
dot list               # estado de los módulos
dot update             # pull del repo + reinstala los módulos de esta máquina + brew/mise/nvim
dot doctor             # qué se desalineó entre esta máquina y el repo
dot edit               # abrir el repo en $EDITOR
dot mac off|on|status  # Mac normal (presentar, prestarla) / volver al entorno fanzine
cd "$(dot cd)"         # ir al repo
```

- `dot mac off` deja la Mac como de fábrica sin desinstalar nada: apaga AeroSpace (sigue
  abierto, las ventanas ocultas vuelven a la pantalla), para sketchybar y borders y muestra el
  menú de macOS. También con `alt+shift+esc`. Apagado, AeroSpace no escucha teclas, así que se
  regresa con `dot mac on`. `dot doctor` sabe que está en pausa y no lo marca como error.
- `dot update` no hace pull si el repo tiene cambios sin commit. Los plugins de nvim quedan
  en las versiones de `lazy-lock.json` (restore, no sync).
- `dot doctor` revisa:
  - cambios sin commit o sin push
  - módulos incompletos
  - paquetes de brew que no están en ningún Brewfile (ni declarados con `# aparte:`)
  - herramientas duplicadas entre brew y mise
  - versiones de mise que faltan
  - symlinks rotos
- Qué módulos tiene cada máquina se guarda en `~/.config/dotfiles/modules` (local). Para que
  `dot doctor` deje de avisar de algo instalado a propósito, agrega su nombre a
  `~/.config/dotfiles/ignore`, uno por línea.

### Abrir proyectos (tmux-sessionizer)

`Ctrl+A f` en tmux (popup) o `Ctrl-f` en zsh: fzf con los repos git de `~/Developer`, con
vista previa de los últimos commits y archivos. Al elegir uno, abre su sesión de tmux en
esa carpeta o cambia a ella si ya existe (● = sesión abierta). `Ctrl+A Tab` vuelve a la
sesión anterior. También: `tmux-sessionizer <carpeta>`. Para buscar en otras carpetas:
`export PROJECT_ROOTS="$HOME/Developer:$HOME/otra"` en `~/.zshrc`. Para ocultar carpetas
(se oculta todo lo de adentro), una ruta por línea en `~/.config/dotfiles/projects-ignore`
(local).

### Atajos (`cheat`)

`alt+shift+a` (ventana flotante), `Ctrl+A ?` (popup en tmux) o `cheat [texto]`: lista
buscable de atajos de AeroSpace, tmux, zsh, nvim, `dot` y la barra. Vive en
`cheat/atajos.txt` (`sección | atajo | descripción`). Para agregar: `cheat add`, que pregunta
sección, atajo y descripción; o `cheat edit`. Los dos hacen commit y push solo de ese archivo,
y tus otras Macs lo reciben con `dot update`.

### Notas rápidas (`n`, `notas`)

Módulo `notas`. Las notas viven en iCloud Drive/Notas, se sincronizan solas entre tus Macs
y se pueden leer desde el iPhone en Archivos. No van al repo, que es público.

- Tomar nota: `alt+shift+n` abre una ventanita; escribes, Enter guarda y se cierra. Desde la
  terminal: `n "llamar al proveedor #taller"`.
- Se organizan solas: el primer `#tag` decide el archivo (`taller.md`), sin tag van a
  `inbox.md`, y dentro de cada archivo se agrupan por día (`## 2026-12-14 (lunes)`).
- Buscar: `alt+shift+s` abre `notas` en una ventanita: todas las notas, la más nueva arriba;
  escribe para filtrar y Enter abre en nvim en esa línea. En la terminal: `notas`,
  `notas taller` (un tema), `notas -l` (temas y cuántas notas), `notas -d` (Finder).

Las ventanitas las abre `ventanita <título> <columnas> <filas> <comando>` (módulo aerospace):
Ghostty sin barra de título, centrada en el monitor donde estás. Si ya hay una abierta la enfoca,
y si AeroSpace la detectó antes de que Ghostty le pusiera el título y la mandó al workspace 2, la
flota y la trae al workspace actual. (`alt+n` y `alt+?` no
se usan porque en teclado ABC escriben la ñ y el ¿.)

### Cuentas de Claude Code (`cuenta`)

Módulo `claude`. Claude Code guarda el login, los settings, el historial y los plugins en un
directorio de configuración (`CLAUDE_CONFIG_DIR`), así que una cuenta por directorio:
`~/.claude` es la principal y `~/.claude-<alias>` las demás. Sirve para repartir el trabajo
entre dos cuentas Max sin salir y entrar.

```sh
cuenta                 # lista: alias, correo y plan; ● = la activa en esta shell
cuenta add trabajo     # crea ~/.claude-trabajo (copia tu settings.json) y abre el login
cuenta trabajo         # esta shell (y la sesión de tmux) usan esa cuenta
cuenta principal       # volver a ~/.claude (también vale su usuario de correo)
```

Para saber cuál estás usando: starship pone un recorte cian con el alias cuando no es la
principal, y dentro de Claude Code la barra de estado (`bin/claude-statusline`) muestra la
cuenta, el modelo, la carpeta, el contexto usado y los límites de 5 h y 7 días. Los panes
nuevos de la sesión de tmux heredan la cuenta; los que ya estaban abiertos no. Los plugins y
los MCP de usuario son por cuenta.

### Módulos

| Módulo | Qué instala | Depende de |
|---|---|---|
| `base` | Homebrew, git, curl, jq, fzf, ripgrep, fd, shellcheck, mise y los comandos `dot` y `cheat` | — |
| `shell` | plugins de zsh, starship, zoxide, eza, bat, wd y el bloque `devops-env` en `~/.zshrc` | base |
| `terminal` | Ghostty, JetBrainsMono Nerd Font, tmux, `tmux-sessionizer` | base |
| `git` | gh, lazygit, colores fanzine de git, perfil de trabajo en `~/Developer/redhat/` | base |
| `ssh` | CLI de 1Password (con autocompletado en zsh); config SSH genérica; baja hosts (`ssh-hosts`) y llaves públicas de 1Password; agrega github.com a `known_hosts` (huellas verificadas) | base |
| `nvim` | Neovim (LazyVim), lua-language-server, stylua; restaura plugins de `lazy-lock.json` | base, git |
| `devops` | mise (`mise/config.toml`) + psql, yq, httpie, oc (OpenShift CLI), Claude Code | base |
| `containers` | docker CLI, docker-compose, colima, sbx (Docker Sandboxes) | base |
| `cli` | btop, htop, dust, duf, entr, hyperfine, tldr, watch, wget, rclone, tree, tailscale, ffmpeg, imagemagick | base |
| `aerospace` | AeroSpace (tiling estilo i3) + bordes fanzine con JankyBorders + `ventanita` (ventanitas de `alt+shift+a`, `alt+shift+n` y `alt+shift+s`) | base |
| `sketchybar` | barra superior fanzine: workspaces de AeroSpace, app activa, volumen, batería, fecha. Oculta el menú de macOS | aerospace, terminal |
| `notas` | `n` y `notas`: notas rápidas en iCloud Drive/Notas, organizadas por `#tag` y día | base |
| `claude` | Claude Code (instalador oficial) y su barra de estado fanzine (cuenta, modelo, carpeta, contexto, límites de uso); `cuenta` para cambiar entre varias cuentas | base |
| `apps` | Raycast, Karabiner-Elements | base |
| `macos` | `defaults` para AeroSpace (Mission Control agrupado, Spaces compartidos entre pantallas, Dock oculto) y Finder | — |
| `work` | gcloud, session-manager-plugin, sqlcl, openjdk, cloud-sql-proxy (no entra en `--all`) | base |

Cada módulo es `modules/<nombre>.sh` (con `DESC`, `DEPS`, `is_installed` e `install`) y sus
paquetes van en `brew/<nombre>.Brewfile`. Para agregar uno, crea ambos y agrégalo a `MODULES` en
`bootstrap.sh`.

Si un destino ya existía como archivo real, se respalda como `<archivo>.bak.<fecha>` antes de
enlazarlo.

### SSH (1Password)

Las llaves privadas viven en 1Password y su agente las sirve con Touch ID. Ningún secreto
toca el repo ni el disco de las máquinas nuevas.

- `ssh/config` (repo, público): solo lo genérico. Usa el agente de 1Password e incluye
  `~/.ssh/config.d/*`. `~/.ssh/config` sigue siendo local (colima le escribe) y lo carga
  desde el bloque `ssh-env`.
- `~/.ssh/config.d/hosts`: hosts que se sincronizan. La fuente es el documento `ssh-hosts`
  en 1Password; el módulo lo baja. Para cambiarlo, edita el documento y corre
  `./bootstrap.sh ssh`.
- `~/.ssh/config.d/local`: hosts solo de esa máquina (p. ej. llaves del trabajo en disco).
  No se sincroniza.
- Cada host apunta a `IdentityFile ~/.ssh/<nombre>.pub`, que el módulo baja de los items
  "SSH Key" de 1Password. El título del item tiene que ser igual al nombre del archivo.

En una máquina nueva, antes de `./bootstrap.sh ssh`, activa en 1Password > Ajustes >
Desarrollador: "Usar el agente SSH" e "Integrar con 1Password CLI". Para una llave nueva:
impórtala en la bóveda Personal (título = nombre del archivo) y agrégale su host a `ssh-hosts`.

### Git por carpeta

- Fuera de `~/Developer/redhat/` todo es personal: `git@github.com:` usa la llave personal
  (`Host github.com` en `ssh-hosts`) y los commits salen con el correo de `~/.gitconfig`.
- Dentro de `~/Developer/redhat/`, `git/redhat.gitconfig` (activado con `includeIf` en
  `~/.gitconfig`) reescribe las URLs de GitHub, SSH o HTTPS, a `github.com-redhat` (llave
  `redhat` en 1Password). También pone el correo de trabajo, que vive en
  `~/.config/git/redhat-identity.gitconfig` (local; el módulo lo pregunta la primera vez).
- `includeIf` aplica a repos ya clonados. Para clonar, usa el alias:
  `git clone git@github.com-redhat:org/repo.git`.

### AeroSpace

Atajos (estilo i3, con `alt`): `hjkl` foco, `shift+hjkl` mover, `1-9` workspace,
`shift+1-9` mandar ventana, `ctrl+h/l` otro monitor, `/` orientación, `f` fullscreen,
`shift+space` flotante, `r` modo resize, `tab` workspace anterior, `shift+c` recargar.
Sin gaps: las ventanas ocupan toda la pantalla (menos la barra). Flotan solas Finder, Ajustes
del Sistema, Calculadora, Monitor de Actividad, Vista Previa, 1Password, Raycast, Karabiner y
cualquier ventana titulada "Ajustes"/"Settings"/"Preferencias" (reglas `on-window-detected`).
Los diálogos flotan siempre. `alt+shift+space` alterna flotante/mosaico a mano.
Workspaces por monitor: 1, 3, 4 y 5 en el DELL P2722H (izquierdo); 2 y 6–9 en el DELL S2725H
(derecho). Cada app nueva se abre en su workspace:
- Ghostty → 2
- Chrome, según el perfil del título de la ventana: "Ricardo" → 1, "Bujia" → 3, "Red Hat" → 5
- app BujiOps → 3

Spotify flota. Todo eso está en la sección APPS POR WORKSPACE de `aerospace.toml`. Si esos monitores no están: con solo la
MacBook todo cae en su pantalla; con un monitor ajeno (un proyector), 1, 3, 4 y 5 quedan en la pantalla
principal y 2 y 6–9 en la otra, así que `alt+shift+2` manda la ventana a presentar.

### SketchyBar

Barra de 30px arriba, en cada monitor, en lugar del menú de macOS (que aparece al llevar el
mouse arriba). Mide lo mismo que el menú para que este la tape completa al aparecer. A la izquierda van los workspaces del monitor en que está cada uno, según la
asignación de AeroSpace:
rosa = con foco, borde ácido = visible en el otro monitor, papel = con ventanas, gris = vacío.
Clic en un número para ir a ese workspace. A la derecha van volumen, batería (se oculta si no
hay) y fecha.

AeroSpace avisa a la barra con `exec-on-workspace-change` y deja 30px arriba (`outer.top`) para
que las ventanas no queden debajo. Si cambias algo en `sketchybar/`, corre `sketchybar --reload`.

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
| `sketchybar/` | `~/.config/sketchybar` | `sketchybarrc` + `plugins/`; colores en `colors.sh` |
| `borders/bordersrc` | `~/.config/borders/bordersrc` | borde rosa en la ventana con foco; `brew services` |
| `bin/claude-statusline` | `~/.local/bin/claude-statusline` | `statusLine` en el `settings.json` de cada cuenta de Claude Code |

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
| python | mise | 3.13 | python global (reemplaza a python@3.13 de brew) |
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
