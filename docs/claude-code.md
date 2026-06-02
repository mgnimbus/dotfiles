# Claude Code CLI

Anthropic's terminal-native AI agent. Same Claude that powers anthropic.com,
but it can read/edit your files, run commands, and operate on your repo.

## Three usage shapes

| Mode | When to use |
| ---- | ----------- |
| **Ask** | Quick question, no edits. *"What does this Terraform module do?"* |
| **Code** | Apply changes to files. *"Add `retention_period: 72h` to mimir values."* |
| **Agent** | Multi-step work. *"Diagnose why otel-collector pods are CrashLoopBackoff."* |

There's no toggle — Claude infers from your prompt. Be explicit if it matters:
*"don't edit files, just answer"*, or *"go ahead and run terraform plan"*.

## The CLAUDE.md system

Two layers — both load on every session.

- **Personal:** `~/.claude/CLAUDE.md` (this repo: `claude/CLAUDE.md`).
  Conventions you want everywhere — terseness, guardrails, your stack.
- **Project:** `<repo>/CLAUDE.md`. Conventions for *this codebase* — module
  layout, hard rules, debugging order.

Both are already authored. Edit them as you learn what works. Project-level
changes affect all teammates who clone the repo (they're committed); personal
ones are private to you.

The project `CLAUDE.md` for `/home/nimbus/observability` already includes:
- Hard rules (no `terraform apply`/`destroy` without confirmation, etc.)
- Debugging order for OTel → LGTM pipeline
- Conventions on Helm/Terraform layout

## Memory system (auto-saves between sessions)

Claude Code maintains per-project memory at
`~/.claude/projects/<slug>/memory/`. It writes:

| Type | What |
| ---- | ---- |
| `user` | Your role, preferences, habits |
| `feedback` | Corrections you give Claude (rule + reason) |
| `project` | Active goals, deadlines, decisions |
| `reference` | Where to find things (Slack channels, dashboards, wikis) |

Three already saved for this project: user profile, setup philosophy, LGTM
platform conventions. Future Claude Code sessions in this repo pick them up
automatically — say *"forget X"* to remove, *"remember Y"* to add.

## Slash commands worth knowing

| Command | What it does |
| ------- | ------------ |
| `/clear` | New conversation (drops context — start fresh after a topic shift) |
| `/compact` | Summarize and continue (when context gets long) |
| `/init` | Generate a CLAUDE.md from the current repo |
| `/review` | Code review on the current PR or branch |
| `/security-review` | Security audit of pending changes |
| `/loop <interval> <prompt>` | Repeat a prompt on an interval (poll a deploy) |
| `/schedule` | Cron-like recurring agent runs (one-time also works) |
| `/usage` / `/extra-usage` | Token / billing usage |
| `/model` | Switch model (Sonnet 4.6 default; Opus 4.7 for harder reasoning) |
| `/effort` | Reasoning depth (low → max). Costs more on max. |
| `/help` | Built-in help |

## In-prompt syntax

| Syntax | Effect |
| ------ | ------ |
| `@<path>` | Inline a file/directory. Claude reads it before answering. |
| `! <command>` | Run an interactive command — its output lands in the convo. |

Use `!` for things Claude can't run itself: `gh auth login`, `aws sso login`,
`vault unseal`, etc.

## Recommended WezTerm workspace pattern

Open a WezTerm **workspace** per "context" (project, incident, cluster) — switch
with `Ctrl-a s`. Each workspace gets 3-4 panes:

```
┌────────────────┬────────────────┐
│ shell          │ k9s / stern    │
│ kubectl, tf    │ live state     │
├────────────────┼────────────────┤
│ claude         │ scratch        │
│ pinned here    │ logcli, aws    │
└────────────────┴────────────────┘
```

Split with `Ctrl-a |` / `Ctrl-a -`, move with `Ctrl-a h/j/k/l`. The
`resurrect.wezterm` plugin saves/restores this layout across reboots
(`Ctrl-a Shift-S` / `Ctrl-a Shift-R`, auto-save every 15 min) — the `claude`
pane comes back so your prompt history persists between operations.

## Effective prompting for ops

- **Be specific about scope.** *"Diagnose CrashLoopBackoff in `loki-write-0`"*
  beats *"loki is broken"*.
- **Cite files when you know them.** `@helm/loki/values-prod.yaml` is faster
  than asking Claude to find it.
- **State guardrails inline if non-default.** *"Don't restart pods"* or
  *"read-only — no edits"*.
- **Pipe context.** `kubectl describe pod ... | claude "what's wrong"` works
  via stdin.
- **Iterative debugging.** Paste an error → ask why → run a command → paste
  result → narrow. Fast and converges.

## Power patterns

- **Compose with shell.** *"Draft a LogQL query for 5xx in nginx-ingress past
  1h"* then paste into `lq` (alias for `logcli query`).
- **Runbook generation.** *"Generate a runbook for restoring Mimir block
  storage from S3 backup. Include exact commands and a rollback step."* Save
  to `runbooks/<name>.md`.
- **Migration assistance.** *"Diff this older Helm values file against the
  new chart's defaults and explain breaking changes."*
- **Plan, then execute.** For risky work: *"Draft a plan, don't edit yet."*
  Review the plan, then *"go."*

## Common pitfalls

- **Don't re-explain context every turn.** Claude remembers within a
  conversation. Just say *"now do X"*.
- **Long-running commands** — Claude can background them; tell it
  *"run in background and notify me when done"*.
- **Wide searches** burn context. Prefer `rg <term>` and paste the output;
  or ask Claude to use the `Explore` subagent.
- **Vague refactors** — request a plan first.

## Cloud features

- `/ultrareview` — multi-agent cloud review of your branch (user-triggered,
  billed separately). Good end-of-day pre-PR pass.

## See also
- [wezterm.md](wezterm.md) — multi-pane workspace setup (leader `Ctrl-a`)
- [`~/.claude/CLAUDE.md`](../claude/CLAUDE.md) — your personal conventions
- [`/home/nimbus/observability/CLAUDE.md`](../../observability/CLAUDE.md) — project conventions
