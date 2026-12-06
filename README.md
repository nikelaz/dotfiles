# dotfiles

Personal environment setup. Setup guides are available for macOS and Linux.

## Layout

```
common/    cross-platform config (Rex, Zed, shell)
macos/     SETUP.md (agent instructions), AeroSpace, Sol
linux/     Debian 13 SETUP.md, GNOME with Forge and ArcMenu, Bash
windows/   (planned)
AGENTS.md  instructions for an AI agent setting up a machine
```

Each OS directory has a `SETUP.md`: instructions for an agent (no scripts), so versions and URLs are looked up fresh each time. File-based configs are symlinked into place. GNOME and Forge bindings are loaded into dconf.

## Usage 

Ask an agent (e.g. Claude Code) in this repo: "set up this machine following AGENTS.md".

## macOS Keybindings

Modifier names: `alt` = Option (⌥), `cmd` = Command (⌘), `ctrl` = Control (⌃), `shift` = Shift (⇧).

### AeroSpace (window manager)

Sway/i3-style. The mod key is `alt`, because `cmd` collides with too many macOS shortcuts. Source: `macos/aerospace/aerospace.toml`.

| Keys | Action |
|---|---|
| `alt+enter` | Open a new Rex window (launches Rex if not running) |
| `alt+shift+q` | Close the focused window |
| `alt+shift+c` | Reload the AeroSpace config |
| `alt+h/j/k/l` or `alt+arrows` | Focus left/down/up/right (wraps around the workspace) |
| `alt+shift+h/j/k/l` or `alt+shift+arrows` | Move the focused window left/down/up/right |
| `alt+1` ... `alt+9`, `alt+0` | Switch to workspace 1-9, and 10 |
| `alt+shift+1` ... `alt+shift+9`, `alt+shift+0` | Move the focused window to workspace 1-9, and 10 |
| `alt+b` | Split horizontally (like sway `splith`) |
| `alt+v` | Split vertically (like sway `splitv`) |
| `alt+s` | Stacking layout (vertical accordion) |
| `alt+w` | Tabbed layout (horizontal accordion) |
| `alt+e` | Toggle split layout (tiles, horizontal/vertical) |
| `alt+f` | Toggle fullscreen |
| `alt+shift+space` | Toggle floating/tiling for the focused window |
| `alt+r` | Enter **resize mode** |

**Resize mode** (after `alt+r`): `h`/`left` narrower, `l`/`right` wider, `k`/`up` shorter, `j`/`down` taller (10px steps). Leave with `enter` or `esc`.

Not supported by AeroSpace (so not bound): focus parent, scratchpad, and sway's `mod+d` launcher and `mod+shift+e` exit. The launcher role is handled by Sol.

### Rex (terminal)

tmux-style. Press the prefix `ctrl+b`, release, then press the next key. Source: `common/rex/init.lua`. In Rex, a "tab" is a window and a "pane" is a block.

| Keys | Action |
|---|---|
| `ctrl+b` `ctrl+b` | Send a literal `ctrl+b` to the program in the pane |
| `ctrl+b` `c` | New tab |
| `ctrl+b` `1` ... `9` | Go to tab 1-9 |
| `ctrl+b` `shift+5` (`%`) | Split the pane, new pane on the right |
| `ctrl+b` `shift+'` (`"`) | Split the pane, new pane below |
| `ctrl+b` `o` | Focus the next pane |
| `ctrl+b` `x` | Close the pane if the tab has several panes, otherwise close the whole tab (undoable) |

### Sol (launcher)

| Keys | Action |
|---|---|
| `option+space` | Open Sol (global shortcut, stored as `option` in the config) |
| `cmd+option+v` | Clipboard manager |
| `cmd+option+q` | Lock the screen |

## Linux Keybindings

See the [GNOME, Forge, and ArcMenu shortcut table](linux/SETUP.md#5-gnome-forge-and-arcmenu).
