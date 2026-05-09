# tmux

Terminal multiplexer. Persistent sessions with windows + panes; survives
disconnects, IDE crashes, and WSL restarts.

## Why it matters
You run incident response, log tailing, and Claude Code in parallel panes.
A tmux session is a persistent workspace — close the terminal, the session
keeps running. tmux-resurrect even brings panes back across reboots.

## Prefix
`Ctrl-a` (overridden from default `Ctrl-b` for ergonomics — pinky stays on home row).

## Daily commands

| Keys | Action |
| ---- | ------ |
| `tmux` | Start a new unnamed session |
| `tmux new -s <name>` | Start named session |
| `tmux a` (or `tmux attach -t <name>`) | Reattach |
| `tmux ls` | List sessions |
| `prefix d` | Detach (session keeps running in background) |
| `prefix s` | Pick a session (interactive list) |
| `prefix $` | Rename session |
| `prefix c` | New window |
| `prefix ,` | Rename window |
| `prefix &` | Kill window |
| `prefix \|` | Vertical split |
| `prefix -` | Horizontal split |
| `prefix h/j/k/l` | Move between panes (vim-style) |
| `prefix H/J/K/L` | Resize pane (held repeat) |
| `prefix x` | Kill pane |
| `prefix z` | Zoom (toggle full-screen) |
| `prefix r` | Reload `~/.tmux.conf` |

## Copy mode (vi)

| Keys | Action |
| ---- | ------ |
| `prefix v` | Enter copy mode |
| `v` | Begin selection |
| `V` | Line selection |
| `y` | Copy to system clipboard (tmux-yank handles WSL clip.exe + macOS pbcopy) |
| `q` | Exit copy mode |

Mouse drag selects; release auto-copies via `y`.

## Plugins (auto-loaded by tpm)

After fresh install on a new machine: launch tmux, then press `prefix Shift-i`
**once** to fetch plugins. Installed:

- `tmux-sensible` — sane cross-platform defaults
- `tmux-yank` — clipboard bridge (WSL `clip.exe`, macOS `pbcopy`)
- `tmux-resurrect` — `prefix Ctrl-s` save, `prefix Ctrl-r` restore (manual)
- `tmux-continuum` — saves every 15min, auto-restores on tmux start

## Workflow recipes

### Per-project session
```bash
tmux new -s observability
prefix |        # vertical split
prefix -        # horizontal split (in active pane)
prefix h        # move left
claude          # pin Claude Code in left-bottom
prefix l        # move right
k9s             # k9s in right pane
```

### Detach and resume later
```bash
prefix d        # detach
# ... close terminal, reboot, whatever ...
tmux a -t observability  # back to exact state
```

### Quick session switcher
`prefix s` opens a fzf-like menu of sessions.

### Send a command to another pane (advanced)
`prefix :send-keys -t 1 "kubectl get pods" Enter`

## Status bar

Shows `<session> │ aws:<profile> │ k8s:<context> │ <time>` — live-updates
every 5s. At a glance you know which AWS account / cluster you're in.

## Tips
- **Don't nest tmux** (tmux inside tmux gets confusing). Use windows instead.
- **Always-running log pane.** Pin `stern -A` in a small pane. Free situational
  awareness.
- **Window indices start at 1**, not 0 — easier number-row reach (`prefix 1`-`9`).
- **Mouse on, but vim-style nav still preferred.** Mouse for copy/scroll only.

## See also
- [claude-code.md](claude-code.md) — for the recommended pane layout
- [wezterm.md](wezterm.md) — terminal emulator that hosts tmux
