# fzf + fzf-tab

The single most important productivity tool in your shell. `fzf` is a fuzzy
finder; `fzf-tab` integrates it into zsh tab completion.

## fzf basics

Three keybindings work everywhere in zsh once `fzf --zsh` is sourced (already done):

| Keys | What |
| ---- | ---- |
| `Ctrl-T` | Insert files (fuzzy-picked from `$PWD` recursively) into the current command |
| `Alt-C` | `cd` into a fuzzy-picked subdirectory |
| `Ctrl-R` | Fuzzy search shell history |

## Inside the fzf picker

| Keys | What |
| ---- | ---- |
| Type | Fuzzy match; spaces = AND; `'foo` = exact match; `^foo` = prefix; `foo$` = suffix; `!foo` = exclude |
| `Ctrl-J` / `Ctrl-K` (or `↓` / `↑`) | Navigate |
| `Tab` | Multi-select (with `--multi`) |
| `Ctrl-/` | Toggle preview |
| `Enter` | Select |
| `Esc` | Cancel |

## Your config (already set)

```zsh
FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix --exclude .git'
FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
FZF_ALT_C_COMMAND='fd --type d --hidden --strip-cwd-prefix --exclude .git'
```

So fzf uses `fd` (faster than `find`) and respects `.gitignore`. Catppuccin
Mocha colors are themed in.

## Workflow recipes

### Edit a file you can't remember the path to
```bash
${EDITOR:-code --wait} "$(fd --type f --hidden --exclude .git | fzf --preview 'bat -n --color=always {}')"
```

### Find a string and jump to the file
```bash
rg --line-number --no-heading OTLPReceiver | fzf --delimiter=: \
  --preview 'bat -n --color=always --highlight-line {2} {1}'
```

### Insert a path mid-command
```bash
helm upgrade loki <Ctrl-T>     # fuzzy-pick a file path
# becomes: helm upgrade loki helm/loki/values-prod.yaml
```

### Re-run something complex from history
`Ctrl-R` then type fragments of the command. Far better than `↑` arrow loops.

### Pick an AWS profile
```bash
asp         # function: fzf profile picker → sets AWS_PROFILE + sso login
```

### Pick a Kubernetes context / pod / workload
```bash
kctx        # context picker
kshell      # pod picker → exec into shell
klogs       # workload picker → stern tail
eksupd      # EKS cluster picker → update-kubeconfig
```

## fzf-tab

Replaces zsh's default tab completion menu with fzf. Type a command, hit
`Tab`, and you get a fuzzy-searchable popup with a preview pane.

### Examples

```bash
cd <Tab>             # fuzzy directory picker with `eza --tree` preview
kubectl describe pod <Tab>     # pod list, with `kubectl describe` as preview
git checkout <Tab>             # branch list with `git log` preview (configured per-command)
```

### Configured previews (in `.zshrc`)
- Generic completions: `eza` for dirs, `bat` for files
- `cd`: tree preview
- `kubectl_*`: `kubectl describe ${type} ${name}`

Add more by adding `zstyle ':fzf-tab:complete:<command>:*' fzf-preview '<cmd>'`
to your `.zshrc.local`.

## Tips
- **Refine searches with operators**: `'val ^prod` matches lines containing
  the literal `val` and starting with `prod`.
- **Multi-select** with `Tab` (need `--multi` flag, or `Ctrl-T` already supports it):
  e.g. `vim <Ctrl-T>`, Tab a few files, Enter — opens all.
- **Pipe anything into fzf manually**: `kubectl get pods -o name | fzf`
- **Don't fight fuzzy matching.** Type just the distinctive letters of what
  you want. `oclvprod` matches `otel-collector-values-prod.yaml`.

## See also
- [shell-replacements.md](shell-replacements.md) — zoxide's `cdi` uses fzf
- [direnv.md](direnv.md) — auto-load AWS_PROFILE etc. when you `cd` into a repo
