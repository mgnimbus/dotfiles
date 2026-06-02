# WezTerm

GPU-accelerated terminal emulator **and** multiplexer. Lua-configured,
cross-platform (Windows + macOS + Linux). Since this setup dropped tmux,
**WezTerm owns panes, tabs, workspaces, and session persistence.**

## Why this one
- **Same `wezterm.lua` works on Windows + macOS** — write once.
- **WSL-native on Windows** (auto-launches into WSL Ubuntu via `default_domain`).
- **GPU acceleration via WebGPU** (Metal on macOS, D3D12 on Windows).
- **Built-in multiplexer** — no separate tmux process to manage.

Your config (`~/.wezterm.lua`):
- JetBrainsMono Nerd Font, 16pt, ligatures on
- Catppuccin Mocha + custom dark-blue background (`#011423`)
- Background image with a dark overlay (legible log text), toggleable
- 50k scrollback, `max_fps=144`, `animation_fps=1`, cursor blink off
- **Leader = `Ctrl-a`** (same prefix as the old tmux setup)

## Install

| Platform | Command |
|---|---|
| macOS | `brew install --cask wezterm font-jetbrains-mono-nerd-font` |
| Windows | `winget install wez.wezterm` (then JetBrainsMono Nerd Font) |
| Linux | `brew install --cask wezterm` (or distro package) |

For Windows, copy the lua config **and the background asset** to `%USERPROFILE%`:
```bash
# from WSL
cp ~/dotfiles/wezterm/.wezterm.lua            /mnt/c/Users/<you>/.wezterm.lua
mkdir -p                                       /mnt/c/Users/<you>/.wezterm-assets
cp ~/dotfiles/wezterm/assets/*                 /mnt/c/Users/<you>/.wezterm-assets/
```
On macOS/Linux `install.sh` symlinks `~/.wezterm-assets` for you. If the asset
is missing the config still loads — the background image is simply skipped.

---

## Multiplexer keybindings (leader = `Ctrl-a`)

Press **`Ctrl-a`** (leader), release, then the key. Mirrors tmux muscle memory.

### Panes
| Keys | Action |
|---|---|
| `Ctrl-a` then `\|` | Split side-by-side |
| `Ctrl-a` then `-` | Split stacked |
| `Ctrl-a` then `h/j/k/l` | Move between panes (vim dirs) |
| `Ctrl-a` then `r` | Resize mode — `h/j/k/l` repeatedly, `Esc`/`Enter` to exit |
| `Ctrl-a` then `z` | Zoom / unzoom pane |
| `Ctrl-a` then `x` | Close pane (confirm) |

### Tabs
| Keys | Action |
|---|---|
| `Ctrl-a` then `c` | New tab |
| `Ctrl-a` then `n` / `p` | Next / previous tab |
| `Ctrl-a` then `1`–`9` | Jump to tab N |

### Workspaces, copy, passthrough
| Keys | Action |
|---|---|
| `Ctrl-a` then `s` | Workspace switcher (tmux "sessions") |
| `Ctrl-a` then `w` | Fuzzy launcher (tabs + workspaces) |
| `Ctrl-a` then `[` | Copy mode (vi-style scrollback nav) |
| `Ctrl-a` then `]` | Paste from clipboard |
| `Ctrl-a` then `a` | Send a literal `Ctrl-a` (e.g. beginning-of-line) |

> **Workspaces ≈ tmux sessions.** Create one by switching to a new name in the
> launcher (`Ctrl-a w` → type a name). Each holds its own set of tabs/panes.

### Session persistence (replaces tmux-resurrect/continuum)
Provided by the `resurrect.wezterm` plugin (the one external dependency, loaded
behind a `pcall` so a fetch failure can never break the terminal):

| Keys | Action |
|---|---|
| `Ctrl-a` then `Shift-S` | Save workspace state |
| `Ctrl-a` then `Shift-R` | Restore (fuzzy-pick a saved workspace) |

State also auto-saves every 15 min. **To remove:** delete the resurrect block +
its two keybindings at the bottom of `.wezterm.lua`.

*Pure-native alternative (macOS / Linux):* run a WezTerm **mux server** and
connect the GUI to it via `config.unix_domains` — panes then survive a GUI
restart with zero plugins. Not used here because the GUI runs on the Windows
side over WSL, where the plugin is simpler.

---

## Appearance toggles

| Keys | Action |
|---|---|
| `Ctrl-Shift-B` | Toggle background image (image ⇄ solid `#011423`) |
| `Ctrl-Shift-O` | Cycle window opacity (0.9 → 1.0 → 0.8) |

The background is a layered config: the image (dimmed via `hsb.brightness`) with
a `#011423` overlay at `opacity = 0.86` on top, so log output stays readable.

## Font / window / misc

| Action | WSL / Linux | macOS |
|---|---|---|
| Increase / decrease / reset font | `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | `Cmd` equivalents |
| Toggle fullscreen | `Alt+Enter` | `Alt+Enter` |
| Clear scrollback | `Ctrl+Shift+K` | `Cmd+K` |
| **Command Palette** (fuzzy menu of every action) | `Ctrl+Shift+P` | `Cmd+Shift+P` |
| Search scrollback | `Ctrl+Shift+F` | `Cmd+F` |

The **Command Palette** is the fastest way to find any action you didn't bind.

---

## WSL2 specifics

`config.default_domain = 'WSL:Ubuntu'` makes WezTerm spawn shells inside WSL
Ubuntu by default. `pwd` lands in your WSL `$HOME`, not Windows. For a
Windows-side PowerShell tab: Command Palette → "Spawn Window" → pick a domain.

## Performance notes (already tuned — change only with a measured reason)
- `front_end = 'WebGpu'` + `webgpu_power_preference = 'HighPerformance'`.
- `max_fps = 144`, `animation_fps = 1` (no easing = less GPU churn).
- `cursor_blink_rate = 0`.
- GPU check: Command Palette → "Show Debug Overlay" → look for steady `fps`.
- The background image is composited on the GPU — negligible cost on WebGpu.

## See also
- [stack-overview.md](stack-overview.md) — how WezTerm fits with the rest
- [starship.md](starship.md) — the prompt rendering inside it
- [vscode.md](vscode.md) — the GUI editor side
