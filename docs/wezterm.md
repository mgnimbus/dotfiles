# WezTerm

GPU-accelerated terminal emulator. Lua-configured, cross-platform (Windows + macOS
+ Linux), with built-in multiplexing. The standalone terminal where you run
tmux + Claude Code + everything else.

## Why this one
- **Same `wezterm.lua` works on Windows + macOS** — write once.
- **WSL-native on Windows** (auto-launches into WSL Ubuntu via `default_domain`).
- **GPU acceleration via WebGPU** (Metal on macOS, D3D12 on Windows).
- **Battle-tested SSH multiplexer** for jumphost work.

Your config (`~/.wezterm.lua`):
- JetBrainsMono Nerd Font, 13pt
- Catppuccin Mocha
- 50k scrollback, max 144fps

## Install

**macOS:** `brew install --cask wezterm font-jetbrains-mono-nerd-font`

**Windows:** download from <https://wezfurlong.org/wezterm/install/windows.html>.
Install the JetBrainsMono Nerd Font from <https://www.nerdfonts.com/font-downloads>
(extract, install all `.ttf` files).

Copy `~/dotfiles/wezterm/.wezterm.lua` to `%USERPROFILE%\.wezterm.lua`. (Or
symlink with `mklink /H` if your dotfiles repo is also on the Windows side.)

## Daily keybindings

| Keys | Action |
| ---- | ------ |
| `Ctrl =` / `Ctrl -` | Font bigger / smaller |
| `Ctrl 0` | Reset font size |
| `Ctrl Shift k` | Clear scrollback |
| `Alt Enter` | Toggle full-screen |
| `Ctrl Shift t` | New tab |
| `Ctrl Tab` / `Ctrl Shift Tab` | Cycle tabs |
| `Ctrl Shift c` / `Ctrl Shift v` | Copy / paste |
| Mouse drag | Select (auto-copies on release) |
| `Ctrl Shift Space` | Quick action menu |

WezTerm has its own pane support, but with tmux already doing that, leave it
mostly unused. Tabs in WezTerm = "outermost" workspace boundaries; tmux
sessions = inner workspace.

## WSL2 specifics

`config.default_domain = 'WSL:Ubuntu'` makes WezTerm spawn shells inside WSL
Ubuntu by default. `pwd` will land in your WSL `$HOME`, not Windows.

## Tips
- **GPU performance:** the `WebGpu` front-end with `HighPerformance` preference
  picks your discrete GPU (RX 6800 XT) over integrated.
- **Cursor blink off** to reduce GPU churn.
- **Truecolor + Nerd Fonts** are required for Starship's icons and the
  Catppuccin Mocha rendering.
- **Disable the tab bar** when only one tab is open (already set).

## When to consider Ghostty / Kitty / Alacritty
- **Ghostty:** macOS/Linux only — no Windows native, so it breaks the
  cross-platform story.
- **Kitty:** great Linux/macOS option but its config DSL is its own thing;
  WezTerm's Lua is more flexible.
- **Alacritty:** minimal, no built-in tabs. You'd lean entirely on tmux.

WezTerm wins specifically because of cross-platform parity.

## See also
- [tmux.md](tmux.md) — multiplexing inside WezTerm
- [starship.md](starship.md) — the prompt rendering inside it
