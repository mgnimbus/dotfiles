# tmux — the muscle-memory cheat sheet

Terminal multiplexer. Persistent sessions, splits, detach/reattach. Same
keybinds on **macOS, WSL2, and any Linux server you SSH into** — the prefix
key is the only thing platform-independent shortcuts go through.

**Prefix in your config: `Ctrl-a`** (overridden from default `Ctrl-b`).

When you see `prefix x` below it means: press `Ctrl-a`, release, then press `x`.

---

## How to read this doc

Commands split by daily frequency. Memorize Tier 1 first; each tier becomes
second nature in 1-2 weeks of daily use. Don't rush ahead.

| Tier | Frequency | Memorize over |
|---|---|---|
| 🟢 Tier 1 | 50+ times/day | Week 1 |
| 🟡 Tier 2 | Several times/day | Week 2 |
| 🔵 Tier 3 | Daily | Weeks 3-4 |
| ⚪ Tier 4 | Weekly / situational | When the need arises |

---

## 🟢 Tier 1 — start here (12 commands)

These cover ~80% of daily tmux use.

### Outside tmux (commands you type at the shell)
| Command | What |
|---|---|
| `tmux` | Start a new unnamed session |
| `tmux new -s obs` | Start a **named** session (always name them) |
| `tmux detach` | To Detach from currenct sessions |
| `tmux a` | **A**ttach to last session |
| `tmux ls` | **L**ist sessions |

### Inside tmux
| Keys | What | Mnemonic |
|---|---|---|
| `prefix d` | **D**etach (session keeps running in background) | most important command in tmux |
| `prefix \|` | Vertical split | `\|` looks like a vertical bar |
| `prefix -` | Horizontal split | `-` looks like a horizontal line |
| `prefix h/j/k/l` | Move between panes (vim) | left/down/up/right |
| `prefix z` | **Z**oom current pane to fullscreen (toggle) | |
| `prefix x` | Kill current pane (asks confirm) | |
| `prefix c` | **C**reate new window (= tab) | |
| `prefix n / p` | **N**ext / **p**revious window | |

---

## 🟡 Tier 2 — for weeks 2-3 (~15 commands)

### Sessions
| Keys | What |
|---|---|
| `prefix s` | Interactive **s**ession picker (TUI list) use k for up and j for down   |
| `prefix $` | Rename current session |
| `prefix L` | Switch to **L**ast session (toggle between two) |
| `tmux kill-session -t obs` | Kill a specific session by name |
| `tmux a -t obs` | Attach to a specific session by name |

### Windows
| Keys | What |
|---|---|
| `prefix 1..9` | Jump to window N |
| `prefix ,` | Rename current window |
| `prefix &` | Kill current window (asks confirm) |
| `prefix w` | Interactive window picker |
| `prefix l` (lowercase L) | Toggle to last window |

### Panes
| Keys | What |
|---|---|
| `prefix H/J/K/L` (capital) | Resize pane in direction (held repeat for repeat-key) |
| `prefix Space` | Cycle preset layouts (even-h, even-v, tiled, main-h, main-v) |
| `prefix !` | Break current pane into its own window |
| `prefix q` | Briefly show pane numbers (press number to jump) |

### Reload config
| Keys | What |
|---|---|
| `prefix r` | Reload `~/.tmux.conf` (your binding) |

---

## 🔵 Tier 3 — copy mode + power (week 3-4)

Copy mode = "pause the pane and scroll/select like vi".

### Enter / exit
| Keys | What |
|---|---|
| `prefix v` | Enter copy mode (your binding) |
| `prefix [` | Same, default binding |
| `q` or `Esc` | Exit copy mode |
| `prefix PgUp` | Enter copy mode AND scroll up one page (one-key shortcut to "look back") |

### Inside copy mode (vi keys, your config)
| Keys | What |
|---|---|
| `h/j/k/l` | Move cursor |
| `w / b / e` | **W**ord forward / **b**ack / **e**nd |
| `gg / G` | Top / bottom of buffer |
| `0 / $` | Start / end of line |
| `Ctrl-u / Ctrl-d` | Half-page up / down |
| `Ctrl-b / Ctrl-f` | Page up / down |
| `/<text>` | Search forward |
| `?<text>` | Search backward |
| `n / N` | Next / previous match |
| `v` | Begin character selection |
| `V` | Begin line selection |
| `Ctrl-v` | Begin block (rectangular) selection |
| `y` | **Y**ank selection to system clipboard (tmux-yank handles WSL clip.exe + macOS pbcopy) |
| `Enter` | Same as `y` |

### Paste
| Keys | What |
|---|---|
| `prefix ]` | Paste tmux's internal paste buffer at cursor |
| `Ctrl+Shift+V` (WSL/Linux) / `Cmd+V` (Mac) | Paste from system clipboard |

---

## ⚪ Tier 4 — power user / situational

### Save & restore (your tmux-resurrect plugin)
| Keys | What |
|---|---|
| `prefix Ctrl-s` | **S**ave session state to disk manually |
| `prefix Ctrl-r` | **R**estore session state |
| (auto) | tmux-continuum saves every 15min, restores on tmux start |

### Synchronize panes
Type the same command into all panes simultaneously — useful for running
the same op on N pods or hosts.

| Keys | What |
|---|---|
| `prefix : setw synchronize-panes on` | Enable |
| `prefix : setw synchronize-panes off` | Disable |

### Move things around
| Keys | What |
|---|---|
| `prefix .` | Move window to a different index |
| `prefix !` | Promote current pane to its own window |
| `prefix m` | Mark current pane (for join-pane operations later) |
| `prefix : join-pane -s :2 -t :1` | Move pane from window 2 into window 1 |
| `prefix : swap-pane -s :2.1 -t :1.0` | Swap two panes |

### Misc
| Keys | What |
|---|---|
| `prefix t` | Show clock in current pane |
| `prefix ?` | Show all keybindings |
| `prefix :` | tmux command prompt |
| `prefix Ctrl-o` | Rotate panes |
| `prefix {` | Swap pane with previous |
| `prefix }` | Swap pane with next |

---

## Daily workflow recipes

### Auto-attach on terminal launch
Add to `~/.zshrc.local` (machine-local override, gitignored):
```zsh
# Auto-attach (or create) the 'obs' session for interactive shells
if [[ -z "$TMUX" && $- == *i* ]]; then
  tmux a -t obs 2>/dev/null || tmux new -s obs
fi
```
Open WezTerm → land in tmux session `obs` automatically.

### Layout for an incident triage
```bash
tmux new -s incident-2026-05-09
# inside tmux:
prefix |        # split right
prefix -        # split bottom of right pane
prefix h        # back to left pane
k9s             # k9s in left
prefix l        # right top pane
stern -A . --since 5m | grep -i error
prefix j        # bottom right
claude          # pin Claude here
```
Save the layout: `prefix Ctrl-s`. After a reboot, `tmux a -t incident-...`
restores everything.

### Long-running operation
```bash
tmux new -s tf-apply
terraform apply tfplan
prefix d        # detach; close laptop
# 30 min later, anywhere:
tmux a -t tf-apply
```
The `terraform apply` keeps running while you're detached.

### Pair-debugging with a teammate
On host:
```bash
tmux new -s pair
chmod 777 /tmp/tmux-1000/   # adjust uid
```
Teammate SSHes in, runs `tmux a -t pair`. Both see the same panes, both
can type.

### Search a giant log dump
```
prefix v        # copy mode
?error          # backward search
n / N           # cycle matches
v               # begin selection
y               # copy to system clipboard
```
Then paste anywhere with `Cmd+V` (Mac) or `Ctrl+Shift+V` (WSL2).

---

## Status bar (your config)

Bottom of every tmux session shows:
```
 obs │ aws:obsrv │ k8s:nimbus │ 14:32
```

Live-updates every 5s. At a glance: which session, which AWS profile, which
k8s context, current time. No more "wait, am I in dev or prod?"

---

## Cross-platform notes (macOS vs WSL2)

tmux keybinds are **identical on macOS and WSL2** because everything goes
through the prefix (`Ctrl-a`), not platform-specific modifiers.

The only platform-specific piece is the clipboard bridge — `tmux-yank`
handles it automatically:
- **macOS** → uses `pbcopy`
- **WSL2** → uses `clip.exe`
- **Linux desktop** → uses `xclip` / `wl-copy`

You don't configure this; it just works.

---

## Common pitfalls

- **Forgetting the prefix.** Every tmux command starts with `Ctrl-a`. Mash
  `j` alone, nothing happens. Train: `Ctrl-a j` is one motion.
- **Detaching vs killing.** `prefix d` detaches; `Ctrl-d` (in the shell)
  ends the shell process and closes the pane. Different fingers, very
  different outcome.
- **Nested tmux** (tmux inside tmux) gets confusing. Use windows instead.
- **Copy-mode `Esc`** exits copy mode. Don't keep mashing it inside your
  real shell — it'll start sending escape sequences.
- **`prefix d` is your friend.** Get comfortable detaching often. Sessions
  are cheap; reboots can't kill them.

---

## When to *not* use tmux

If your workflow is purely local short-lived terminals (open terminal, run
a few commands, close), tmux's prefix overhead can feel like friction. The
benefit kicks in at:

- SSH-heavy workflows (jumphosts, EKS bastions)
- Long-running operations (`terraform apply`, `helm upgrade`)
- Cross-reboot continuity
- Pinned Claude Code panes that survive WezTerm closes

For your stack (AWS/EKS/LGTM ops + Claude Code), tmux earns its place.

## See also
- [stack-overview.md](stack-overview.md) — how tmux fits with WezTerm + zsh + starship
- [wezterm.md](wezterm.md) — the terminal emulator hosting tmux
- [claude-code.md](claude-code.md) — pinning Claude Code in a tmux pane
