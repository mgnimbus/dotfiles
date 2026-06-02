# git-delta

Better git diffs: syntax highlighting, side-by-side mode, line numbers,
hunk navigation, file-level summaries.

## Why it matters
Diffs are the primary way you read code changes (PRs, `git log -p`, `gd`,
`tfpd`). Delta makes them legible. The default `git diff` output is dense
and unstructured.

## Wire it up

Add to `~/.gitconfig` (do this on each machine — not in dotfiles repo by
default since it touches global config):

```ini
[core]
    pager = delta

[interactive]
    diffFilter = delta --color-only

[delta]
    navigate = true            # n / N to jump between sections
    side-by-side = true        # 2-column diffs
    line-numbers = true
    syntax-theme = Catppuccin Mocha

[merge]
    conflictstyle = zdiff3

[diff]
    colorMoved = default
```

Quick install:
```bash
cat <<'EOF' >> ~/.gitconfig
[core]
    pager = delta
[interactive]
    diffFilter = delta --color-only
[delta]
    navigate = true
    side-by-side = true
    line-numbers = true
    syntax-theme = Catppuccin Mocha
[merge]
    conflictstyle = zdiff3
[diff]
    colorMoved = default
EOF
```

## Daily usage

There's nothing to "do" — once configured, every `git diff`, `git log -p`,
`git show` flows through delta automatically.

| Keys (in delta) | Action |
| --------------- | ------ |
| `n` / `N` | Jump to next / prev hunk (with `navigate = true`) |
| `q` | Quit (it's piped through `less -R` by default) |

## Your `tfpd` function

```zsh
tfpd() { terraform plan -no-color "$@" | delta; }
```

Renders `terraform plan` output through delta — block-by-block diffs of
resources are far easier to scan than the raw output.

## Tips
- **`side-by-side` is a personal call.** If your terminal is narrow, comment
  it out and stick with unified diffs.
- **Themes:** `delta --list-syntax-themes` to see options. Catppuccin Mocha
  matches your prompt.
- **Pager:** delta uses less by default; `LESS='-R --mouse'` (already in your
  zshrc) gives mouse scroll.
- **For CI / scripts:** delta detects non-TTY and emits plain output, so it
  doesn't break automation.

## See also
- [gh-dash.md](gh-dash.md) — PR/CI triage dashboard
- [fzf.md](fzf.md) — fuzzy file + history search
