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
                │  WezTerm    (emulator +  │ ← GUI window + panes/tabs/
                │             multiplexer) │   workspaces + persistence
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

## 3. Multiplexer (built into WezTerm)

A multiplexer lets one terminal window host **many** shells, with split panes,
multiple tabs/windows, and named **workspaces**. This setup used to run tmux
for that; **WezTerm now does it natively**, so there's one fewer process and
one fewer config to maintain.

### What you get

1. **Panes / tabs** — text-only tiling inside one OS window (`Ctrl-a |`,
   `Ctrl-a -`, `Ctrl-a c`).
2. **Workspaces** — like tmux *sessions*: named groups of tabs/panes you switch
   between (`Ctrl-a s`).
3. **Persistence** — the `resurrect.wezterm` plugin saves/restores workspace
   layout across restarts (`Ctrl-a Shift-S` / `Ctrl-a Shift-R`, auto-save every
   15 min) — the role tmux-resurrect/continuum used to play.

The leader key is **`Ctrl-a`** — the same prefix as the old tmux config, so the
muscle memory carries over. For ops where `terraform apply` runs for 20 minutes
or Windows Update reboots weekly, the saved workspace brings the layout back.

See [wezterm.md](wezterm.md) for the full keybinding cheat sheet.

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

1. **WezTerm** captures the keystrokes; routes them to the active pane and sends
   them through a pseudo-terminal (PTY) into the program running there: **zsh**.
2. **zsh** parses the input. Recognizes `kubectl` as a command. Spawns
   `kubectl` as a child process; pauses while it runs.
3. **kubectl** does its API call to the cluster, prints output, exits.
4. **zsh** receives the exit; needs to redraw the prompt → asks **starship**
   for the prompt string.
5. **starship** runs its modules (k8s, aws, git, terraform, …) — each reads
   the relevant context (env vars, kubeconfig, git status) — and returns a
   colored, decorated prompt string.
6. **zsh** prints that prompt; WezTerm draws it on screen via GPU.

Each layer is replaceable. Swap WezTerm for Ghostty: every other layer still
works. Swap zsh for bash: starship still works. Swap starship for
powerlevel10k: every other layer is unchanged.

---

## TL;DR

| Layer | Job | Yours |
|---|---|---|
| Terminal emulator | The GUI window | **WezTerm** |
| Multiplexer | Persistent multi-shell sessions | **WezTerm** (built-in) |
| Shell | Command interpreter | **zsh** |
| Prompt | Context display | **starship** |

If a colleague asks "what's your terminal", the precise answer is **"WezTerm
(multiplexing itself) running zsh themed with starship"**. Most people just say
"WezTerm" because it's the visible part — but each layer is doing real work.

## See also
- [wezterm.md](wezterm.md) — terminal emulator + multiplexer deep-dive
- [starship.md](starship.md) — prompt config tweaks
