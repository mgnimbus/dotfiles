# docs/ — tool reference

Concise per-tool guides for the tooling installed in this dotfiles repo.
Each doc is reference + the workflows you'll actually use, scoped to AWS + EKS
+ LGTM observability work.

Read order if you want a tour: `changes.md` → `claude-code.md` → `wezterm.md` →
the rest as needed.

## Concept primer (start here if anything below is unfamiliar)
- [stack-overview.md](stack-overview.md) — what zsh / WezTerm / starship are, and how they layer

## What changed in this session
- [changes.md](changes.md) — full audit of the migration, backup paths, alias mapping

## AI / editor
- [claude-code.md](claude-code.md) — Claude Code CLI: prompting, memory, slash commands
- [vscode.md](vscode.md) — tracked settings + minimal extension set

## Terminal / shell
- [wezterm.md](wezterm.md) — terminal **and** multiplexer (leader `Ctrl-a`)
- [starship.md](starship.md)
- [shell-replacements.md](shell-replacements.md) — eza, bat, zoxide
- [fzf.md](fzf.md) — fzf + fzf-tab
- [direnv.md](direnv.md)

## Kubernetes
- [k9s.md](k9s.md)
- [stern.md](stern.md)
- [kubectx-kubens.md](kubectx-kubens.md)

## Git / GitHub
- [gh-dash.md](gh-dash.md)
- [delta.md](delta.md)

## Terraform
- [terraform-tools.md](terraform-tools.md) — tflint + terraform-docs

## Observability
- [logcli.md](logcli.md)
