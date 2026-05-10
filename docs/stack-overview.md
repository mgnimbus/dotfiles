# What is what — the terminal stack explained

Your "terminal" isn't one program. It's a stack of separate components, each
swappable, each doing one thing well. Knowing the layers lets you reason about
where to fix problems and why we picked each piece.

## The stack

```
                ┌──────────────────────────┐
                │  starship   (prompt)     │ ← what the prompt shows
                ├──────────────────────────┤
                │  zsh        (shell)      │ ← interprets your commands
                ├──────────────────────────┤
                │  tmux       (multiplexer)│ ← persistence + splits (optional)
                ├──────────────────────────┤
                │  WezTerm / Ghostty / ... │ ← the GUI window
                ├──────────────────────────┤
                │  OS  (Linux / macOS)     │
                └──────────────────────────┘
```

Each layer talks to the one below via a well-defined interface (PTY, ANSI
escape codes, signals). You can swap layers independently — the same `zsh`
config works inside WezTerm, Ghostty, Kitty, Alacritty, or an SSH session.

---

## 1. Terminal emulator (the GUI window)

The program that draws characters on screen, accepts your keyboard/mouse
input, and supports fonts, colors, scrollback, splits/tabs, clipboard.

**It does NOT understand commands.** It's just a window — it sends your
keystrokes to whatever program is running inside (a shell, usually) and
renders that program's output.

Think of it as the **monitor + keyboard for the shell**.

### WezTerm — the one you're using

GPU-accelerated, Lua-configurable, cross-platform (Windows + macOS + Linux).
Built-in tab/pane support, SSH multiplexer, robust Unicode/ligature/font
handling.

**Why it for you:** the same `wezterm.lua` works on your Windows + WSL setup
and on the Mac. That cross-platform parity is rare.

### Ghostty

Newer competitor (launched late 2024 by Mitchell Hashimoto — same person
behind Vagrant, HashiCorp, Terraform). Zig-written, very fast, native-feel
on macOS. **macOS + Linux only — no Windows native.** That alone disqualified
it for your dual-machine workflow. If you ever go Mac-only, it's a great
alternative.

### Others (so you know what they are)

| Emulator | Notes |
|---|---|
| **Kitty** | GPU-accelerated, Python-configured. macOS + Linux only. |
| **Alacritty** | Minimal, no built-in tabs/splits. Cross-platform. Pairs naturally with tmux. |
| **iTerm2** | macOS-only. The long-time default for senior Mac devs. |
| **Windows Terminal** | Microsoft's, Windows-only, fine but limited config. |
| **Warp** | AI-native, opinionated, telemetry concerns. Not picked for you. |

The terminal emulator is mostly invisible once configured. You set fonts +
colors + a couple of keybinds, then forget it exists.

---

## 2. Shell

The program that runs **inside** the terminal emulator. It reads your typed
commands, parses them, runs other programs, manages env vars, expands globs,
handles history, redirection, pipes, completion.

When you type `kubectl get pods | grep error`, it's the shell that:
1. Splits this into two commands at the `|`
2. Spawns `kubectl`
3. Pipes its stdout into `grep`
4. Waits for both to finish
5. Prints the prompt again

### zsh — the one you're using

The Z shell. Modern Unix shell, descendant of `sh`/`ksh`/`bash`. **Default
on macOS since Catalina (2019).** Better tab completion, recursive globbing
(`**/*.tf`), array support, plugin/theme ecosystem. The plugins you have
(`zsh-autosuggestions`, `zsh-syntax-highlighting`, `fzf-tab`) make zsh
qualitatively faster to use than bash.

You're running zsh on both WSL and Mac — one shell config, one set of
aliases, identical experience.

### The other shells

| Shell | What it is |
|---|---|
| **bash** | The classic. Installed everywhere. Your *scripts* should usually be `#!/usr/bin/env bash` for portability across servers. Your *interactive shell* is zsh. |
| **fish** | Friendly, autosuggestions out of the box. **Not POSIX-compatible** — its scripting syntax differs from bash/zsh, so existing shell scripts don't run as-is. |
| **nushell** | Structured-data-first shell — pipes pass tables, not text. Cool concept; not yet mainstream. |

The **shell ≠ the terminal emulator**. You can run zsh inside any emulator.
They're independent and communicate over a PTY.

---

## 3. Multiplexer (tmux)

A program that lets one terminal window host **many** shells, with split
panes, multiple windows, and — crucially — **persistent sessions** that
survive the terminal closing.

### What it actually does

1. **Splits** one terminal into panes/windows (text-only tiling, inside one
   OS window)
2. **Detaches** running shells from the terminal — they keep running in the
   background even after you close the window
3. **Reattaches** them later, even from a different terminal emulator or via
   an SSH session

### Why both WezTerm panes AND tmux?

WezTerm's panes are **GUI panes**. They die when WezTerm closes.

tmux's panes live in a **server process**. Close WezTerm; reopen; `tmux a`
brings everything back exactly as it was — `cd`s, running processes,
scrollback content, layout.

For ops where you SSH into jumphosts, where `terraform apply` runs for
20 minutes, where Windows Update reboots once a week: tmux pays back. For
purely local short sessions: skip it, use WezTerm panes alone.

See [tmux.md](tmux.md) for the muscle-memory cheat sheet.

---

## 4. Prompt theming (starship)

The text rendered before the cursor — telling you context: which directory
you're in, which git branch, which Kubernetes context, which AWS profile,
which Terraform workspace, exit code, command duration.

### Why starship over alternatives

A **single binary** that hooks into any shell (bash/zsh/fish/PowerShell/
nushell) via `eval "$(starship init <shell>)"`. Configured in **one TOML
file**, cross-shell, cross-machine.

It replaces shell-specific prompt theming systems:
- **oh-my-zsh themes** — zsh-only, slow on big git repos
- **powerlevel10k** — fast and great, but zsh-only
- **bash-it themes** — bash-only

Starship works in all of them with the same config.

### What yours shows

```
~/observability  master ❯                                  ☸ nimbus(loki) 󰅟 obsrv 󱁢 default in 2.3s
└─ left side ─────┘                                        └─── right side ────────────────────────┘
   directory + git                                          k8s + AWS + tf workspace + cmd duration
```

---

## How they connect — concrete example

You type `kubectl get pods` and press Enter:

1. **WezTerm** captures the keystrokes; sends them through a pseudo-terminal
   (PTY) into the program it's hosting — which is **tmux**.
2. **tmux** routes the keystrokes to the active pane's running program: **zsh**.
3. **zsh** parses the input. Recognizes `kubectl` as a command. Spawns
   `kubectl` as a child process; pauses while it runs.
4. **kubectl** does its API call to the cluster, prints output, exits.
5. **zsh** receives the exit; needs to redraw the prompt → asks **starship**
   for the prompt string.
6. **starship** runs its modules (k8s, aws, git, terraform, …) — each reads
   the relevant context (env vars, kubeconfig, git status) — and returns a
   colored, decorated prompt string.
7. **zsh** prints that prompt; passes it through tmux; into WezTerm; which
   draws it on screen via GPU.

Each layer is replaceable. Swap WezTerm for Ghostty: every other layer still
works. Swap zsh for bash: tmux/starship still work. Swap starship for
powerlevel10k: every other layer is unchanged.

---

## TL;DR

| Layer | Job | Yours |
|---|---|---|
| Terminal emulator | The GUI window | **WezTerm** |
| Multiplexer | Persistent multi-shell sessions | **tmux** |
| Shell | Command interpreter | **zsh** |
| Prompt | Context display | **starship** |

If a colleague asks "what's your terminal", the precise answer is **"WezTerm
hosting tmux running zsh themed with starship"**. Most people just say
"WezTerm" because it's the visible part — but each layer below it is doing
real work.

## See also
- [tmux.md](tmux.md) — muscle-memory tier list
- [wezterm.md](wezterm.md) — terminal emulator deep-dive
- [starship.md](starship.md) — prompt config tweaks
