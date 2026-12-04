# dotfiles

Personal environment setup. macOS is supported now; Linux and Windows are not commited yet.

## Layout

```
common/    cross-platform config (Rex, Zed, zsh)
macos/     SETUP.md (agent instructions), AeroSpace, Sol
linux/     (planned)
windows/   (planned)
AGENTS.md  instructions for an AI agent setting up a machine
```

Each OS directory has a `SETUP.md`: instructions for an agent (no scripts), so versions and URLs are looked up fresh each time. Configs from `common/` and the OS folder are symlinked into place.

## Usage 

Ask an agent (e.g. Claude Code) in this repo: "set up this machine following AGENTS.md".

It installs: a C compiler, Homebrew, AeroSpace, Sol, Rex, Neovim (config cloned from github.com/nikelaz/neovim-config), Zed (secondary editor, vim mode), Brave with the Bitwarden extension, GitHub CLI (`gh`), CLI tools (`jq`, `ripgrep`, `fd`, `fzf`, `bat`), nvm + Node LTS with global `pnpm` and `serve`, and a global git config (it asks for your name and email) plus an SSH key for git. Rust, Odin, a container runtime (Docker Desktop, Podman, OrbStack or Colima) local Kubernetes, React Native tooling, PostgreSQL tooling and API testing tools (Bruno, HTTPie, Postman, Insomnia) are optional: the agent asks per machine.

## Keybindings

- AeroSpace: `alt` as mod, sway-style (see `macos/aerospace/aerospace.toml`). `alt+enter` opens Rex.
- Rex: tmux-style prefix `ctrl+b` (`common/rex/init.lua`).
- Sol: `option` opens it; window management is `ctrl+option+arrows` (`macos/sol/config.json`).
