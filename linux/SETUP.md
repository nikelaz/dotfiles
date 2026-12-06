# Linux setup for Debian 13 and GNOME

Work through the steps in order. Check the current state and skip any step that already passes. Move existing files aside as `<name>.bak.<timestamp>` before replacing them. `$DOT` is the absolute path to this repo. This guide targets our Debian 13 GNOME setup.

## 1. System packages

- Check `uname -s`, `/etc/os-release`, and `gnome-shell --version`.
- On Debian, refresh APT and install missing packages with `sudo apt install build-essential curl git gh bash jq ripgrep fd-find fzf bat fastfetch gnome-terminal dconf-cli python3-gi`. Let the user enter any sudo password directly in their terminal. If the packaged GitHub CLI lacks a needed option, install the current stable binary from [GitHub CLI releases](https://github.com/cli/cli/releases/latest) in `~/.local/bin`.
- Debian provides `fdfind` and `batcat`. If `fd` and `bat` are missing, create `~/.local/bin` and symlink those names to `/usr/bin/fdfind` and `/usr/bin/batcat`, respectively.
- Verify Fastfetch with `fastfetch --version`.

## 2. Editors and shell configuration

- Install the latest stable Linux build of [Neovim](https://github.com/neovim/neovim/releases/latest) for the machine architecture. If installing a release archive under `~/.local/opt`, link its `bin/nvim` into `~/.local/bin`. Install [Zed](https://zed.dev/docs/linux) using its official stable Linux instructions.
- If `~/.config/nvim` is missing, clone [the Neovim config](https://github.com/nikelaz/neovim-config) there. If a different config occupies the path, back it up first.
- Install the native image editor with `sudo apt install gimp`. Verify with `gimp --version` and check for GIMP in the GNOME app launcher.
- Create parent directories as needed. Keep existing correct symlinks.

| Source | Target |
|---|---|
| `$DOT/linux/bash/bashrc` | `~/.config/dotfiles/bashrc` |
| `$DOT/common/zed/settings.json` | `~/.config/zed/settings.json` |

- Back up `~/.bashrc`, then add `source "$HOME/.config/dotfiles/bashrc"` once. Put machine-local shell settings in `~/.bashrc.local`. GNOME Terminal uses the account login shell.

## 3. nvm and Node LTS

1. If `~/.nvm` is missing, install the current stable release of [nvm](https://github.com/nvm-sh/nvm/releases/latest) with its official instructions. Set `PROFILE=/dev/null` if running the installer so the repo-managed shell config supplies the initialization.
2. Source `~/.nvm/nvm.sh`, run `nvm install --lts` and `nvm alias default 'lts/*'`, then install any missing global tools with `npm install -g pnpm serve`.
3. Verify with `bash -ic 'node -v && pnpm -v && serve --version'`. When moving to a newer LTS, `nvm install --lts --reinstall-packages-from=default` carries over global npm packages.

## 4. Git, SSH, and GitHub

1. Check `git config --global --get user.name` and `git config --global --get user.email`. Ask the user for both values or confirm any existing values with them. Set the supplied identity globally, then set `init.defaultBranch` to `main` and `core.editor` to `nvim`.
2. Ask which Git host they use. If a key already exists, ask whether to reuse it or generate a separate key under a new filename. Otherwise have the user run `ssh-keygen -t ed25519 -C "<email>" -f ~/.ssh/id_ed25519`, with any passphrase entered by the user. Never print or copy the private key.
3. For GitHub, verify existing SSH access with `ssh -T git@github.com`. GitHub returns status 1 when it successfully authenticates and prints its no-shell message. If needed, use `gh auth login --hostname github.com --git-protocol ssh --web` in the user's terminal. Add `--skip-ssh-key` if the user already registered the key. Verify with `gh auth status`.

## 5. GNOME, Forge, and ArcMenu

1. As the desktop user, check for Forge (`forge@jmmaranan.com`) and ArcMenu (`arcmenu@arcmenu.com`) with `gnome-extensions info <uuid>`. Before installing or enabling ArcMenu, install its dependencies with `sudo apt install libgnome-menu-3-0 gir1.2-gmenu-3.0`. Install releases compatible with the installed GNOME Shell for any missing extensions, then enable each with `gnome-extensions enable <uuid>`. Run the remaining commands in the active GNOME session. [Forge](https://extensions.gnome.org/extension/4481/forge/) · [ArcMenu](https://extensions.gnome.org/extension/3628/arcmenu/)
2. Review the keys in `linux/gnome/keybindings.dconf` against any customized shortcuts. The profile sets ten fixed workspaces. Save a snapshot, then load the tracked profile into GNOME's settings database:

   ```sh
   dconf dump /org/gnome/ > "$HOME/.config/dconf/gnome.bak.$(date +%Y%m%d%H%M%S)"
   dconf load /org/gnome/ < "$DOT/linux/gnome/keybindings.dconf"
   ```

3. Register the terminal binding in GNOME's custom shortcut list, keeping the other entries:

   ```sh
   /usr/bin/python3 - <<'PY'
   from gi.repository import Gio

   settings = Gio.Settings.new("org.gnome.settings-daemon.plugins.media-keys")
   key = "custom-keybindings"
   path = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/dotfiles-terminal/"
   bindings = settings.get_strv(key)
   if path not in bindings:
       if not settings.set_strv(key, [*bindings, path]):
           raise SystemExit("Unable to register the GNOME Terminal shortcut")
       Gio.Settings.sync()
   PY
   ```

4. Verify Forge and ArcMenu report `State: ACTIVE` and `gsettings get org.gnome.desktop.wm.preferences num-workspaces` returns `10`. If ArcMenu tried to load before its GMenu dependency was installed, log out and back in to clear the cached error. Open two terminals with **Alt+Enter**, try focus and move in each direction, switch to workspace 10 with **Alt+0**, and try fullscreen and float. Press **Alt+Space**, type an app name, and press Enter to launch it. Reload the dconf file after edits.

| Keys | Action |
|---|---|
| Alt+Enter | Open a GNOME Terminal window |
| Alt+Space | Open ArcMenu's centered standalone Runner |
| Alt+F3 | Open GNOME's window menu |
| Alt+Shift+Q | Close the focused window |
| Alt+H/J/K/L or Alt+arrows | Focus left/down/up/right |
| Alt+Shift+H/J/K/L or Alt+Shift+arrows | Move the focused window left/down/up/right |
| Alt+1 through Alt+9, Alt+0 | Switch to workspaces 1 through 10 |
| Alt+Shift+1 through Alt+Shift+9, Alt+Shift+0 | Move the focused window to workspaces 1 through 10 |
| Alt+B / Alt+V | Set horizontal / vertical split |
| Alt+S / Alt+W | Toggle stacking / tabs. Press the same shortcut again to return to a split |
| Alt+E | Toggle the split orientation |
| Alt+F | Toggle fullscreen |
| Alt+Shift+Space | Toggle floating for the focused window |
| Ctrl+Alt+H/J/K/L | Resize the right or bottom edge in 10-pixel steps (narrower / taller / shorter / wider) |

Focus at a workspace edge follows Forge's directional search. Forge uses direct resize bindings and has no AeroSpace-style resize mode or reload shortcut.

Automatic split direction is disabled. New layouts on landscape displays start side by side. To stack more windows in the right column, focus the right window and press **Alt+V** before opening the next one. **Alt+B** sets a left/right split explicitly, including on portrait displays.

### Window focus appearance

Install the [Focus extension](https://extensions.gnome.org/extension/3924/focus/) release compatible with the installed GNOME Shell. Enable it with `gnome-extensions enable focus@scaryrawr.github.io` and confirm it is active before changing the Forge border. Back up GNOME settings as above, then apply `dconf load /org/gnome/ < "$DOT/linux/gnome/window-opacity.dconf"`. Switch between two windows to verify that the active window is fully opaque and the inactive window uses 95% opacity.

### GNOME desktop theme

1. Install `sassc gnome-themes-extra gtk2-engines-murrine gnome-shell-extension-user-theme` with APT. Clone [Colloid GTK Theme](https://github.com/vinceliuice/Colloid-gtk-theme) under `~/src` and check its current installer options.
2. Build Gruvbox Dark with rimless windows and menus, standard GNOME window buttons, and the floating Shell panel. Use a temporary home for the upstream installer so it writes its GTK 4 files there.

   ```sh
   stage=$(mktemp -d)
   mkdir -p "$stage/home" "$stage/themes"
   HOME="$stage/home" bash "$HOME/src/Colloid-gtk-theme/install.sh" \
     --dest "$stage/themes" --color dark --tweaks gruvbox rimless normal float --libadwaita
   ```

3. Move the generated `Colloid-Dark-Gruvbox` directory into `~/.local/share/themes/` and move `$stage/home/.config/gtk-4.0` into that theme directory as `libadwaita`. Link the generated `libadwaita/gtk.css` and `libadwaita/assets` into `~/.config/gtk-4.0/`. Back up existing targets first.
4. Back up GNOME settings with `dconf dump /org/gnome/ > "$HOME/.config/dconf/gnome.bak.$(date +%Y%m%d%H%M%S)"`. Then import `dconf load /org/gnome/ < "$DOT/linux/gnome/colloid-gruvbox.dconf"` and enable User Themes with `gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com`. If GNOME has yet to discover the newly installed extension, log out and back in before retrying the enable command. Verify the panel and Quick Settings use Colloid, and reopen Files or Settings to check the GTK 4 theme.

### GNOME Terminal colors

Apply the Gruvbox Dark Hard background and a lighter cream foreground to the default GNOME Terminal profile. The ANSI accent colors come from `gruvbox.nvim`. Neovim uses a transparent background, so the terminal background also sets the editor's canvas.

```sh
profile_id=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
profile_path="/org/gnome/terminal/legacy/profiles:/:${profile_id:?No default GNOME Terminal profile}/"
dconf dump "$profile_path" > "$HOME/.config/dconf/gnome-terminal.bak.$(date +%Y%m%d%H%M%S)"
dconf load "$profile_path" < "$DOT/linux/gnome/terminal-gruvbox.dconf"
```

### Desktop wallpaper

The current wallpaper is the 16:9 crop of Sarmat Batagov's Unsplash photo `bpWilHprnHg`. Keep the edited image in `~/Pictures/Wallpapers/sarmat-batagov-bpWilHprnHg-unsplash-16x9.jpg`. Select it under GNOME Settings → Appearance. The local crop is stored outside this repo.

## 6. Brave and Bitwarden

- Install [Brave stable for Linux](https://brave.com/linux/) from its official repository. Verify with `brave-browser --version`. Ask before switching the default browser.
- Ask whether to enable the Bitwarden extension. If requested, open the [Bitwarden downloads page](https://bitwarden.com/download/) and select the Brave extension. The user confirms the browser install prompt and signs in themselves. Verify it appears in `brave://extensions`. Ask before installing a separate Bitwarden app.

## 7. Languages, containers, and Kubernetes (ask first)

- **Rust**. Install [rustup](https://rustup.rs/) with the stable toolchain and without editing shell startup files. Verify `rustc --version` and `cargo --version`.
- **Odin**. Download the latest monthly Linux asset from the [Odin releases](https://github.com/odin-lang/Odin/releases/latest). Extract to `~/.local/opt/odin` with its standard library and link its executable into `~/.local/bin`. Check the release's runtime requirements and verify `odin version`.
- **Containers**. Ask which runtime to install. For rootless Podman on Debian, install `podman uidmap passt slirp4netns`. Verify with `podman info` and `podman run --rm docker.io/library/hello-world`.
- **Kubernetes**. Ask which local cluster and whether the user also wants Helm and k9s. For Podman, use [kind's rootless instructions](https://kind.sigs.k8s.io/docs/user/rootless/) with the latest stable [kind](https://kind.sigs.k8s.io/docs/user/quick-start/) binary. Install [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/) within one minor version of the cluster. Run `KIND_EXPERIMENTAL_PROVIDER=podman kind create cluster` in a delegated systemd user scope if needed. Install [Helm](https://helm.sh/docs/intro/install/) and [k9s](https://k9scli.io/topics/install/) only if requested. Verify `kubectl cluster-info` and `kubectl get nodes`.

## 8. React Native and Android (ask first)

- Confirm whether the user wants Android Studio, a JDK, SDK and emulator, Watchman, and Expo EAS. Follow the [current React Native environment guide](https://reactnative.dev/docs/set-up-your-environment) for the recommended JDK and Android SDK versions.
- Install [Android Studio](https://developer.android.com/studio/install) and have the user accept the Android SDK licenses. In SDK Manager install the recommended platform and build-tools, platform-tools, command-line tools, Android Emulator, and the matching system image. Create an AVD in Device Manager. Verify acceleration with `emulator -accel-check` and check for `/dev/kvm` and user access to it if acceleration is unavailable.
- The Linux Bash config adds platform-tools, the emulator, and the SDK command-line tools to PATH when the SDK directory exists. It uses `~/Android/Sdk` by default. Set an alternate `ANDROID_HOME` and the selected `JAVA_HOME` in the machine-local shell config.
- Use the current [Watchman Linux installation instructions](https://facebook.github.io/watchman/docs/install). Use `npm install -g eas-cli` if Expo EAS is requested.
- Verify with `java -version`, `adb version`, `emulator -list-avds`, `watchman --version`, and `eas --version` as applicable.

## 9. PostgreSQL and API tools (ask first)

- Ask about client tools, a specific host server major version, and a GUI client. On Debian `sudo apt install postgresql-client` provides `psql`, `pg_dump`, and `pg_restore`. Install a server only if requested. For the GUI, install [DBeaver Community](https://dbeaver.io/download/) if selected.
- Ask which API testing tool the user wants. HTTPie is available as `httpie` on Debian. Verify with `http --version`.

## 10. Coding agents, skills, and MCP (ask first)

1. Check if `claude` and `codex` already exist and install only the requested missing CLIs. Use the official [Claude Code](https://code.claude.com/docs/en/setup) or [Codex](https://developers.openai.com/codex/cli/) install instructions. The user signs in interactively.
2. Ask whether to install skills. Clone [droid-bay](https://github.com/nikelaz/droid-bay) into `~/src/droid-bay` if needed. List directories containing `skills/<name>/SKILL.md` and ask which to link. Symlink each selected directory into `~/.claude/skills` and/or `~/.agents/skills` for the chosen agents. Verify each symlink resolves and restart the agents to load changes.
3. Ask which of the following MCP servers to register. Check each project's README for current requirements. Use the agent's CLI to register at user scope. The typical forms are `claude mcp add --scope user <name> -- npx -y <package>@latest` and `codex mcp add <name> -- npx -y <package>@latest`. Verify with `claude mcp list` and `codex mcp list`. If the agents start outside Bash, use `/bin/bash -c 'source "$HOME/.config/dotfiles/bashrc"; exec npx "$@"' -- -y <package>@latest` so they can find Node through nvm. Use a separate profile with `--headless --isolated` for the browser servers. Chrome DevTools accepts `--executablePath` and Playwright accepts `--executable-path`. Keep API keys out of the repo.

| Server | npm package |
|---|---|
| Context7 | `@upstash/context7-mcp` |
| Chrome DevTools | `chrome-devtools-mcp` |
| Playwright | `@playwright/mcp` |

### Choices on the current Debian 13 machine

- Rust and Odin, rootless Podman with a kind cluster, kubectl, Helm, and k9s.
- React Native for Android with Android Studio, Temurin JDK, the Android SDK and a Pixel 7 virtual device, Watchman, and Expo EAS.
- PostgreSQL client tools, DBeaver Community, and HTTPie.
- Claude Code and Codex with all 16 droid-bay skills selected during setup and all three MCP servers. The browser servers use isolated, headless Brave sessions.
- Brave and GIMP. The Bitwarden extension was skipped.

These choices describe this machine. Ask again before installing optional tools on another machine.

## 11. Finish

Verify `cc --version`, `gh auth status`, `gnome-terminal --version`, `gnome-extensions info forge@jmmaranan.com`, `gnome-extensions info arcmenu@arcmenu.com`, `zed --version`, `brave-browser --version`, and `bash -ic 'nvim --version; jq --version; rg --version; fd --version; fzf --version; bat --version; node -v && pnpm -v && serve --version'`. Report any remaining interactive steps and which optional items were verified.
