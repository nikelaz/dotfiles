# macOS setup (for an agent)

Work through the steps in order. For each one, check first and skip it if the check already passes. Do not overwrite existing files: move them to `<name>.bak.<timestamp>` first. `$DOT` is the root of this repo.

## 1. C compiler
- Check: `xcode-select -p` succeeds (full Xcode also counts).
- Otherwise run `xcode-select --install`. Ask the user to finish the dialog, then continue.
- Verify: `cc --version`.

## 2. Homebrew
- Check: `command -v brew`.
- Otherwise install it using the official command from https://brew.sh. Make sure `brew shellenv` is set up for the user's shell.

## 3. Brew packages
- `brew install --cask nikitabobko/tap/aerospace` (AeroSpace, i3-like tiling WM)
- `brew install --cask sol` (launcher)
- `brew install --cask zed` (secondary graphical editor, vim mode)
- `brew install jq ripgrep fd fzf bat` (CLI tools)
- `brew install neovim git gh` (`gh` is GitHub's CLI, which agents use for PRs, issues and CI)

## 4. Rex (terminal), latest stable
Rex is not in Homebrew. Never use a hardcoded version.
1. Fetch the stable appcast: `https://blob.superlogical.com/public/rex-app/stable/appcast.xml`.
2. Take the `enclosure url` of the newest item (highest `sparkle:version`), which is a `.dmg`.
3. Download it to a fresh temp directory, mount it with `hdiutil attach -nobrowse`, copy `Rex.app` to `/Applications`, then detach.
4. If the appcast is unreachable or has changed shape, check Rex's website for the current download, or ask the user. Do not guess a URL.
- Verify: `/Applications/Rex.app` exists. The app updates itself afterwards.
- Ask the user to turn on **Remote Control** in Rex Settings → General. This can't be automated. AeroSpace's `alt-enter` binding needs it to open a new Rex window (`client.window.new` via the `rex` CLI); without it the binding does nothing.

## 5. Config symlinks
Symlink (do not copy) so that edits in the repo take effect:

| Source | Target |
|---|---|
| `$DOT/macos/aerospace/aerospace.toml` | `~/.aerospace.toml` |
| `$DOT/macos/sol/config.json` | `~/.config/sol/config.json` |
| `$DOT/common/rex/init.lua` | `~/.config/rex/init.lua` |
| `$DOT/common/zed/settings.json` | `~/.config/zed/settings.json` |

Create parent directories as needed. If the target is already a correct symlink, leave it.

## 6. Neovim config
- If `~/.config/nvim` is not already a git clone of it, move any existing one aside and run `git clone https://github.com/nikelaz/neovim-config ~/.config/nvim`.

## 7. nvm and Node LTS
1. If `~/.nvm` is missing, install nvm from https://github.com/nvm-sh/nvm. Use the latest release tag from the GitHub releases page and the official install method. Do not edit `~/.zshrc` by hand for this, because step 8 handles it.
2. In a shell that sources `~/.nvm/nvm.sh`: `nvm install --lts && nvm alias default 'lts/*'`.
3. Install the global npm packages (with the nvm Node active):
   - `npm install -g pnpm` (package manager for Node projects)
   - `npm install -g serve` (static file server)
- Verify: `zsh -ic 'node -v && pnpm -v && serve --version'` prints three versions.
- nvm keeps global packages per Node version. When installing a newer Node later, use `nvm install --lts --reinstall-packages-from=default` so `pnpm` and `serve` carry over.

## 8. zsh
- Make sure `~/.zshrc` contains `source "$DOT/common/zsh/zshrc"` (add it once only).
- Secrets belong in `~/.zshrc.local`, never in this repo.

## 9. Git config
Name and email are personal and differ per machine, so they are **asked, never guessed or copied from the repo**.
1. Check `git config --global user.name` and `git config --global user.email`. If either is set, show the values and ask whether to keep them.
2. If missing (or the user wants to change them), ask the user for their full name and email, then set them with `git config --global user.name "<name>"` and `git config --global user.email "<email>"`.
3. Set these defaults: `git config --global init.defaultBranch main` and `git config --global core.editor nvim`.
4. Verify with `git config --global --list`.

The git config is written to `~/.gitconfig` and is deliberately not tracked in this repo, because it holds the user's email.

## 10. SSH key for git
1. If `~/.ssh/id_ed25519` already exists, **do not overwrite it**. Ask the user whether to reuse it or create a separate key (e.g. `id_ed25519_<purpose>`).
2. Otherwise create one with the email from step 9 as the comment: `ssh-keygen -t ed25519 -C "<email>" -f ~/.ssh/id_ed25519`. A passphrase is strongly recommended, and the user must type it themselves. If you can't take interactive input, ask them to run the command in this session with the `!` prefix.
3. Make sure `~/.ssh/config` (mode 600, dir mode 700) has this block for the key, appending it and leaving existing entries alone:
   ```
   Host *
     AddKeysToAgent yes
     UseKeychain yes
     IdentityFile ~/.ssh/id_ed25519
   ```
4. Load it into the agent and keychain: `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`.
5. Ask the user which git host they use. For GitHub, authenticate `gh` and upload the key in one go: `gh auth login` (choose GitHub.com, SSH, and select `~/.ssh/id_ed25519.pub` when asked to upload). This login is interactive, so ask the user to run it with the `!` prefix. Then verify with `gh auth status`.
   - If the user doesn't want `gh` or uses another host, print the **public** key (`cat ~/.ssh/id_ed25519.pub`) and ask them to add it in the host's settings (GitHub: Settings > SSH and GPG keys).
6. Verify with `ssh -T git@github.com` (or the matching host). A "successfully authenticated" message is the pass.

Never print, copy or commit the private key (the file without `.pub`). `~/.ssh` is not tracked in this repo.

## 11. Browser: Brave and Bitwarden
1. Install Brave: `brew install --cask brave-browser`. Ask whether to make it the default browser (the user confirms the macOS prompt; this can't be fully automated).
2. **Bitwarden extension.** Brave is Chromium-based, and extensions come from the Chrome Web Store. There is no supported "install extension" CLI, so try these in order and tell the user which one worked:
   1. **External extension file.** Confirm the current Bitwarden extension ID on Bitwarden's official download page (https://bitwarden.com/download/); at the time of writing it is `nngceckbapebfimnlniiiahkandclblb`, but verify it. Then create `~/Library/Application Support/BraveSoftware/Brave-Browser/External Extensions/<id>.json` containing `{"external_update_url": "https://clients2.google.com/service/update2/crx"}`. Brave picks it up on next launch and may ask the user to enable it. Do not claim success until the user confirms the extension appears in `brave://extensions`.
   2. **Fallback, if it isn't there after a relaunch:** open the store page in Brave (`open -a "Brave Browser" "https://chromewebstore.google.com/detail/<id>"`) and ask the user to click "Add to Brave".
3. Logging in to Bitwarden is the user's job; never ask for or handle their master password.
4. Ask whether they also want the Bitwarden desktop app (`brew install --cask bitwarden`) or the CLI (`brew install bitwarden-cli`). Skip them if not.
- Verify: `/Applications/Brave Browser.app` exists, and the user confirms the extension is visible.

## 12. Containers (ask first)
**Ask the user whether they want a container runtime on this machine, and which one.** Present these options, and let them choose or decline:

| Option | Install | Notes |
|---|---|---|
| Docker Desktop | `brew install --cask docker-desktop` | Most common; GUI included; has licensing terms for larger companies |
| Podman | `brew install podman`, then `podman machine init && podman machine start` | Daemonless, open source; `podman-desktop` cask is an optional GUI |
| OrbStack | `brew install --cask orbstack` | Fast and light on macOS; free for personal use only |
| Colima | `brew install colima docker`, then `colima start` | Open source, CLI only, runs the standard `docker` CLI |

If the user is undecided, describe the trade-offs in a sentence each and ask again rather than picking for them. Verify with `docker run --rm hello-world` (or `podman run --rm hello-world` for Podman). Docker Desktop and OrbStack need to be opened once to finish setup.

### Kubernetes (ask first)
**Ask whether they want a local Kubernetes environment**, and skip it if not. Never assume yes just because a container runtime was installed.
- Always install the client tools: `brew install kubectl`. Offer `helm` and `k9s` (a terminal UI) as extras and install only what they accept.
- Cluster, depending on the runtime chosen:
  - Docker Desktop or OrbStack: use the built-in Kubernetes. Ask the user to enable it in the app's settings (or enable it for them if it can be scripted).
  - Podman or Colima: `brew install kind` (or `minikube` or `k3d`; ask which they prefer, `kind` is the default suggestion), then create a cluster, e.g. `kind create cluster`. For Colima, `colima start --kubernetes` is also an option.
- Verify: `kubectl cluster-info` and `kubectl get nodes` show a ready node.

## 13. React Native (ask first)
**First ask whether they want React Native development set up on this machine at all.** If not, skip this step entirely. If yes, ask about each item and install only what they accept. Check the current React Native "Set up your environment" docs for any change in requirements before installing.

Tell the user what is already covered: Xcode (iOS builds) and CocoaPods are handled in earlier steps, and Node comes from nvm.

1. **Target platforms.** Ask: iOS, Android, or both? Skip the Android items if they choose iOS only.
2. **Watchman** (file watching for Metro): `brew install watchman`. Recommended for everyone; ask for confirmation.
3. **iOS** (if chosen): the simulator runtime is downloaded in Xcode (Settings > Components), and `sudo xcodebuild -runFirstLaunch` must be run once. Ask the user to run it with the `!` prefix, since it needs sudo.
4. **Android** (if chosen), ask about each:
   - **JDK:** `brew install --cask zulu@17` (the version React Native docs recommend; check the docs for the current one).
   - **Android Studio:** `brew install --cask android-studio`. After first launch, the user installs the SDK and an emulator image through the setup wizard.
   - **Command-line platform tools** (`adb`): `brew install --cask android-platform-tools`. Optional if Android Studio is installed.
   - Add `export ANDROID_HOME="$HOME/Library/Android/sdk"` and `$ANDROID_HOME/platform-tools` (and `emulator`) to PATH in `$DOT/common/zsh/zshrc`.
5. **Expo tooling.** Ask whether they use Expo or bare React Native. If Expo: ask about `npm install -g eas-cli` (builds and submissions) and the `expo-orbit` cask (launches builds on simulators). Note that `npx expo` needs no global install.
- Verify: `watchman --version`, `java -version`, `adb --version` (as applicable), and `xcrun simctl list devices` for iOS.

## 14. PostgreSQL (ask first)
**First ask whether they want PostgreSQL tooling on this machine at all.** If not, skip this step. Tell them that for multi-service work, a Postgres container or in-cluster instance (from the containers step) per project is common, and that a host server is often unnecessary. Then ask about each item:

1. **Client tools** (`psql`, `pg_dump`, `pg_restore`): `brew install libpq`. It is keg-only, so add `$(brew --prefix libpq)/bin` to PATH in `$DOT/common/zsh/zshrc`. Alternatively the full server package provides them too.
2. **A Postgres server on the host?** Ask yes or no, and **which major version** (list what is current with `brew search /^postgresql@/` and offer the newest stable plus the previous one). If yes: `brew install postgresql@<version>`, add its `bin` directory to PATH (keg-only), and start it with `brew services start postgresql@<version>`.
3. **A GUI client.** Ask which, or none: TablePlus (`brew install --cask tableplus`, paid with a free tier), DBeaver Community (`brew install --cask dbeaver-community`, free), or pgAdmin (`brew install --cask pgadmin4`, free).
4. **A nicer CLI.** Ask about `pgcli` (`brew install pgcli`, autocomplete and syntax highlighting).
- Verify: `psql --version`, and if a server was installed, `psql postgres -c 'select version();'`.

## 15. API testing (ask first)
**Ask whether they want an API testing tool on this machine, and which.** Offer:

| Option | Install | Notes |
|---|---|---|
| Bruno | `brew install --cask bruno` | GUI; collections are plain files, so they live well in git |
| HTTPie | `brew install httpie` | CLI only; friendly `http` command |
| Postman | `brew install --cask postman` | GUI; account and cloud sync |
| Insomnia | `brew install --cask insomnia` | GUI |

They may pick several or none. If unsure, suggest Bruno (GUI) and/or HTTPie (CLI), and let them decide. Verify GUI apps by checking `/Applications`, and HTTPie with `http --version`.

## 16. AI coding agents (ask first)
**Ask which agent CLIs the user wants on this machine:** Claude Code, Codex, both or neither. Skip the rest of this step if neither.

1. **Install** (check each first with `command -v`):
   - Claude Code: `brew install --cask claude-code`
   - Codex: `brew install --cask codex`
   - If a cask is missing or outdated, use the vendor's current install instructions instead of guessing.
2. **Log in:** this is interactive and the user's job. Ask them to run `claude` (and `codex`) with the `!` prefix and sign in. Never handle their credentials or API keys.

### Skills (ask first)
**Ask whether they want their skills collection installed.** It lives at https://github.com/nikelaz/droid-bay, in the `skills/` directory (each skill is a folder containing a `SKILL.md`). Ignore the repo's other directories, including `setup-tui`; do not use its installer.
1. Clone it: `git clone https://github.com/nikelaz/droid-bay ~/Developer/droid-bay`, or `git pull` if it already exists.
2. List the skills in `skills/` and **ask which ones to install** (all, or a chosen subset), since the set changes over time.
3. Install each chosen skill by symlinking its folder, so a `git pull` in the clone updates it: `ln -sfn ~/Developer/droid-bay/skills/<name> <dir>/<name>`, into each directory that matches the agents chosen above:
   - Claude Code: `~/.claude/skills/`
   - Codex and other agents: `~/.agents/skills/`
   Create the directories if needed. If a real (non-link) folder with that name already exists, move it aside as `<name>.bak.<timestamp>` first.
4. Verify: each chosen skill resolves under the target directories and contains `SKILL.md`. Tell the user to restart their agent so it picks up the skills.

### MCP servers (ask first)
**Ask whether they want MCP servers set up**, and offer exactly these three. Install only the ones they accept, and for the agents they chose (Claude Code, Codex or both). Do not suggest or add any others.

| Server | npm package | Purpose |
|---|---|---|
| Context7 | `@upstash/context7-mcp` | Current, version-specific library docs |
| Chrome DevTools | `chrome-devtools-mcp` | Drive and inspect a browser: console, network, screenshots |
| Playwright | `@playwright/mcp` | Browser automation and testing |

All three run through `npx` (Node comes from step 7). Check each package's README for the current run command and any options before adding it, because they change. A typical form is `npx -y <package>@latest`.
- Claude Code: `claude mcp add --scope user <name> -- npx -y <package>@latest`, then `claude mcp list` to verify.
- Codex: `codex mcp add <name> -- npx -y <package>@latest` (check `codex mcp --help` for the current syntax), then `codex mcp list`.
- If a server asks for an API key or token (Context7 can use one for higher limits), ask the user; never put secrets in this repo. Use `~/.zshrc.local` or their password manager.
- Playwright may need to download browsers on first use. Chrome DevTools MCP officially supports Chrome; other Chromium browsers such as Brave may work but are not guaranteed. To use Brave, either add `--executablePath=\"/Applications/Brave Browser.app/Contents/MacOS/Brave Browser\"` (the server launches Brave with its own fresh profile), or start Brave yourself with `--remote-debugging-port=9222 --user-data-dir=<a dedicated dir>` and add `--browser-url=http://127.0.0.1:9222`. Chrome requires a non-default user data directory for remote debugging, which also keeps the user's real profile and Bitwarden unexposed. Test it with a simple page load and tell the user honestly if it doesn't work.

## 17. Optional languages (ask first)
These are per-machine. **Before installing, ask the user whether they want each one on this machine** (Rust, Odin), and skip any they decline. Do not assume the answer from other machines.

- **Rust:** install `rustup` from the official source (https://rustup.rs), choose the default stable toolchain, and make sure `~/.cargo/bin` is on PATH in the user's shell. Verify: `rustc --version`, `cargo --version`.
- **Odin:** `brew install odin` (this pulls in LLVM, which is large, so mention that when asking). Verify: `odin version`.

## 18. Finish
Ask the user to launch AeroSpace and Sol and grant their Accessibility permissions. This can't be automated. Then report what was installed, what was skipped, and anything that failed.
