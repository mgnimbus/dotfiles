# WezTerm

GPU-accelerated terminal emulator. Lua-configured, cross-platform (Windows +
macOS + Linux), with built-in multiplexing. The standalone terminal where
you run tmux + Claude Code + everything else.

## Why this one
- **Same `wezterm.lua` works on Windows + macOS** — write once.
- **WSL-native on Windows** (auto-launches into WSL Ubuntu via `default_domain`).
- **GPU acceleration via WebGPU** (Metal on macOS, D3D12 on Windows).
- **Battle-tested SSH multiplexer** for jumphost work.

Your config (`~/.wezterm.lua`):
- JetBrainsMono Nerd Font, 13pt
- Catppuccin Mocha
- 50k scrollback, max 144fps
- Both `Ctrl`-based (Linux/Windows) and `Cmd`-based (Mac) keybinds for the
  shortcuts I added

## Install

| Platform | Command |
|---|---|
| macOS | `brew install --cask wezterm font-jetbrains-mono-nerd-font` |
| Windows | `winget install wez.wezterm` (then JetBrainsMono Nerd Font) |
| Linux | `brew install --cask wezterm` (or distro package) |

For Windows, copy the lua config to the Windows `%USERPROFILE%`:
```bash
# from WSL
cp ~/dotfiles/wezterm/.wezterm.lua /mnt/c/Users/<your-windows-user>/.wezterm.lua
```

## Daily keybindings — WSL/Linux + macOS

WezTerm has many built-in defaults. Below: the ones that come default + the
explicit ones in your config. Both `Ctrl+Shift` (Linux/WSL) and `Cmd`
(macOS) versions are listed.

### Tabs

| Action | WSL / Linux | macOS |
|---|---|---|
| New tab | `Ctrl+Shift+T` | `Cmd+T` |
| Close tab | `Ctrl+Shift+W` | `Cmd+W` |
| Next tab | `Ctrl+Tab` (or `Ctrl+Shift+]`) | `Cmd+Shift+]` |
| Previous tab | `Ctrl+Shift+Tab` (or `Ctrl+Shift+[`) | `Cmd+Shift+[` |
| Jump to tab N (1-9) | `Ctrl+Shift+<N>` | `Cmd+<N>` |

### Native panes (you'll mostly let tmux do this)

| Action | WSL / Linux | macOS |
|---|---|---|
| Vertical split | `Ctrl+Shift+Alt+"` | `Cmd+Shift+Alt+"` |
| Horizontal split | `Ctrl+Shift+Alt+%` | `Cmd+Shift+Alt+%` |
| Move between panes | `Ctrl+Shift+Arrow` | `Cmd+Shift+Arrow` |
| Close pane | `Ctrl+Shift+W` | `Cmd+W` |

### Copy / paste

| Action | WSL / Linux | macOS |
|---|---|---|
| Copy explicit selection | `Ctrl+Shift+C` | `Cmd+C` |
| Paste | `Ctrl+Shift+V` | `Cmd+V` |
| Mouse drag | auto-copies on release | auto-copies on release |
| Paste primary selection | `Shift+RightClick` | `Cmd+Shift+V` (varies) |

### Search / discovery

| Action | WSL / Linux | macOS |
|---|---|---|
| **Command Palette** (fuzzy menu of every action) | `Ctrl+Shift+P` | `Cmd+Shift+P` |
| Search scrollback | `Ctrl+Shift+F` | `Cmd+F` |
| Quick Select Mode (URLs etc.) | `Ctrl+Shift+Space` | `Cmd+Shift+Space` |

The **Command Palette** is the single most useful shortcut. Forget any
keybind? `Ctrl+Shift+P` (or `Cmd+Shift+P` on Mac), type a few letters of the
action, hit Enter. Same UX as VSCode.

### Font / window

| Action | WSL / Linux | macOS |
|---|---|---|
| Increase font | `Ctrl+=` | `Cmd+=` |
| Decrease font | `Ctrl+-` | `Cmd+-` |
| Reset font | `Ctrl+0` | `Cmd+0` |
| Toggle fullscreen | `Alt+Enter` | `Alt+Enter` (or `Cmd+Enter`) |
| Clear scrollback | `Ctrl+Shift+K` | `Cmd+K` |

### Copy mode (vi-style scrollback nav)

Activate via Command Palette → "Activate Copy Mode" (or bind a custom key).
Once inside:
| Keys | Action |
|---|---|
| `h/j/k/l` | Move |
| `gg / G` | Top / bottom |
| `/<text>` | Search forward |
| `v` | Begin selection |
| `Enter` | Copy selection, exit copy mode |
| `Esc` / `q` | Exit |

(You'll mostly use **tmux's** copy mode instead — same vi keys, but
persistent across reboots.)

---

## WSL2 specifics

`config.default_domain = 'WSL:Ubuntu'` makes WezTerm spawn shells inside WSL
Ubuntu by default. `pwd` will land in your WSL `$HOME`, not Windows.

If you want a Windows-side PowerShell tab too: Command Palette →
"Spawn Window" → pick a different domain, or add a launch_menu entry to
`.wezterm.lua`.

---

## Tips

- **Command Palette > memorizing keybinds.** Just hit `Ctrl/Cmd+Shift+P` and
  type. Discoverable, never forgets.
- **GPU performance check:** Command Palette → "Show Debug Overlay" → look
  for `fps`. Should be 60+ steady on your RX 6800 XT (WSL) and any modern
  Mac.
- **Cursor blink off** to reduce GPU churn (already set).
- **Truecolor + Nerd Fonts** are required for Starship's icons and the
  Catppuccin Mocha rendering.
- **Disable the tab bar** when only one tab is open (already set — looks
  cleaner, more vertical space).

---

## When to consider Ghostty / Kitty / Alacritty

| Emulator | Why you might switch |
|---|---|
| **Ghostty** | macOS-only setup; native macOS feel matters more than Windows parity |
| **Kitty** | You prefer Python config, Linux-heavy workflow |
| **Alacritty** | You want minimalism; tmux fully owns layout |

WezTerm wins specifically because of cross-platform parity for your
WSL2 + macOS dual-machine setup.

## See also
- [stack-overview.md](stack-overview.md) — how WezTerm fits with the rest
- [tmux.md](tmux.md) — what runs inside WezTerm
- [starship.md](starship.md) — the prompt rendering inside it
