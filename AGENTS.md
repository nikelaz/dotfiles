# Instructions for agents

Goal: reproduce the user's environment on a fresh machine by following the setup instructions. There are deliberately no install scripts. Check the current state, do what is missing, and look up the latest versions yourself.

1. Detect the OS (`uname -s`). Follow `macos/SETUP.md` on Darwin and `linux/SETUP.md` on Linux. For Windows, ask the user before creating `windows/SETUP.md` in the same format.
2. On Linux, run the verification commands in `linux/SETUP.md`. On macOS, verify `brew --version`, `cc --version`, `gh auth status`, `ls /Applications/{Rex,AeroSpace,Sol,Zed}.app "/Applications/Brave Browser.app"`, `nvim --version`, `jq --version`, `rg --version`, `fd --version`, `fzf --version`, `bat --version`, and `zsh -ic 'node -v && pnpm -v && serve --version'`.

Ask the user for their git name and email (see `macos/SETUP.md`). Never invent them or reuse values from files in this repo.

Never ask for or handle the user's Bitwarden master password or other passwords.

Never overwrite an existing SSH key, and never print or commit a private key.

Optional tools (Rust, Odin, a container runtime, Kubernetes, React Native tooling, PostgreSQL tooling, API testing tools, Claude Code and Codex CLIs, skills, MCP servers) are installed only if the user says yes for this machine. Always ask; never carry over an earlier answer.

`gh` is installed so agents can work with GitHub (PRs, issues, CI). Use it instead of the web UI when the user asks for GitHub tasks.

Rules:
- Config lives in this repo. Symlink file-based config and import GNOME settings through dconf. Edit the repo copy.
- Shared config goes in `common/`; OS-specific config goes in the OS directory.
- Never put secrets in the repo. Sol's `state.json` is deliberately not tracked.
- Never pin versions or download URLs in the instructions. Say where to find the latest.
- Back up before replacing: `<name>.bak.<timestamp>`.
- When the user's setup changes (new tool, new shortcut), update the config and the matching `SETUP.md` together.
