Familiarization checklist

  Work through these in order. ~20 minutes total.

  1. Confirm config + font (1 min)

  - pwd → should be /home/nimbus
  - echo "󰅟 ☸ 󱁢" → if you see boxes, font issue
  - starship explain → should print Catppuccin colors

  2. Tabs (3 min)

  ┌───────────────────────────┬───────────────┐
  │           Keys            │    Action     │
  ├───────────────────────────┼───────────────┤
  │ Ctrl+Shift+T              │ New tab       │
  ├───────────────────────────┼───────────────┤
  │ Ctrl+Tab / Ctrl+Shift+Tab │ Cycle tabs    │
  ├───────────────────────────┼───────────────┤
  │ Ctrl+Shift+W              │ Close tab     │
  ├───────────────────────────┼───────────────┤
  │ Ctrl+Shift+1..9           │ Jump to tab N │
  └───────────────────────────┴───────────────┘

  (With tmux, you'll mostly use one WezTerm tab. Tmux owns the split layout inside it.)

  3. Native splits (skim, then ignore — let tmux do this)

  ┌──────────────────┬────────────────────┐
  │       Keys       │       Action       │
  ├──────────────────┼────────────────────┤
  │ Ctrl+Shift+Alt+" │ Split horizontal   │
  ├──────────────────┼────────────────────┤
  │ Ctrl+Shift+Alt+% │ Split vertical     │
  ├──────────────────┼────────────────────┤
  │ Ctrl+Shift+Arrow │ Move between panes │
  └──────────────────┴────────────────────┘

  4. Copy / paste (2 min)

  - Drag-select with mouse → auto-copies on release
  - Ctrl+Shift+C / Ctrl+Shift+V for explicit copy/paste
  - Shift+RightClick paste from primary selection
  - Try selecting a kubectl pod name, then Ctrl+Shift+V it after kubectl describe pod

  5. Search the scrollback (1 min)

  - Ctrl+Shift+F → opens search bar at top
  - Type, then Enter jumps to matches
  - Useful for finding "ERROR" in a long log dump

  6. Copy mode (vi-style scrollback nav) (3 min)

  - Ctrl+Shift+Space opens the command palette
  - Type "Activate Copy Mode" → Enter
  - Now vi keys work: j/k/h/l, gg/G, /<text>, v to select, Enter to copy
  - Esc exits

  (You'll still mostly use tmux's copy mode. WezTerm's is a fallback when not in tmux.)

  7. Command palette (1 min)

  - Ctrl+Shift+Space → fuzzy menu of every WezTerm action
  - This is how you discover keybinds you don't remember
  - Try: type "font" → see size adjustments, font config

  8. Font scaling (30s)

  ┌───────────┬───────────────────┐
  │   Keys    │      Action       │
  ├───────────┼───────────────────┤
  │ Ctrl+=    │ Bigger            │
  ├───────────┼───────────────────┤
  │ Ctrl+-    │ Smaller           │
  ├───────────┼───────────────────┤
  │ Ctrl+0    │ Reset             │
  ├───────────┼───────────────────┤
  │ Alt+Enter │ Toggle fullscreen │
  └───────────┴───────────────────┘

  9. Clear scrollback (10s)

  - Ctrl+Shift+K — your config explicitly binds this. Useful between debug sessions.

  10. GPU/perf sanity check (1 min)

  - Ctrl+Shift+L → "Show Debug Overlay" → look for fps
  - Should be 60+ steady on your RX 6800 XT
  - If it's CPU-rendered, you'll see "Front End: Software" — fix by setting front_end = 'WebGpu' (already set in your config)

  ├───────────┼───────────────────┤
  │ Ctrl+0    │ Reset             │
  ├───────────┼───────────────────┤
  │ Alt+Enter │ Toggle fullscreen │
  └───────────┴───────────────────┘

  9. Clear scrollback (10s)

  - Ctrl+Shift+K — your config explicitly binds this. Useful between debug sessions.

  10. GPU/perf sanity check (1 min)

  ├───────────┼───────────────────┤
  │ Ctrl+-    │ Smaller           │
  ├───────────┼───────────────────┤
  │ Ctrl+0    │ Reset             │
  ├───────────┼───────────────────┤
  │ Alt+Enter │ Toggle fullscreen │
  └───────────┴───────────────────┘

  9. Clear scrollback (10s)

  - Ctrl+Shift+K — your config explicitly binds this. Useful between debug sessions.

  10. GPU/perf sanity check (1 min)

  - Ctrl+Shift+L → "Show Debug Overlay" → look for fps
  - Should be 60+ steady on your RX 6800 XT
  - If it's CPU-rendered, you'll see "Front End: Software" — fix by setting front_end = 'WebGpu' (already set in your config)

  - Ctrl+Shift+L → "Show Debug Overlay" → look for fps
  - Should be 60+ steady on your RX 6800 XT
  - If it's CPU-rendered, you'll see "Front End: Software" — fix by setting front_end = 'WebGpu' (already set in your config)

  11. Hyperlink click (10s)

  - kubectl logs -f pod → if a URL appears, Ctrl+Click opens in browser

  12. Multiplex into a remote host (skip for now)

  WezTerm has its own SSH multiplexer. You'll likely never use it because tmux on the remote does the job. Park this.

  13. Real workflow test

  This is the one that matters. Open WezTerm → run:
  tmux new -s obs
  # inside tmux:
  # Ctrl-a |        ← vertical split
  # Ctrl-a -        ← horizontal split
  # in pane 1: cd ~/observability && k9s
  # in pane 2: cd ~/observability && claude
  # in pane 3: stern -A
  # Ctrl-a d        ← detach
  # close WezTerm.
  # reopen WezTerm. tmux a -t obs    ← back to exact layout

  This is your primary muscle memory: WezTerm hosts → tmux multiplexes → Claude/k9s/stern do work.

  ---
  Things you can ignore (anti-tour)

  - Workspaces — like tmux sessions but at WezTerm level. Skip; tmux already does this and tmux works on remote hosts too.
  - Quick Select Mode (Ctrl+Shift+Space → "Quick Select") — niche, you won't need it daily.
  - Custom Lua keybinds — your config already covers what you need. Don't tweak until you have a specific pain.
  - Image protocols (sixel, iTerm2) — niche; mostly relevant if you want chafa previews of images. Skip.

  ---
  After install, run a final check from WSL

  ls -la /mnt/c/Users/medag/.wezterm.lua && \
    echo "config copied; launch WezTerm now"

  If WezTerm opens and lands in zsh with your theme + icons rendering, you're done. Same drill on the Mac later (brew install --cask wezterm
  font-jetbrains-mono-nerd-font — install.sh handles it)