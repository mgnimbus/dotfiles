# direnv

Loads/unloads environment variables based on the current directory. The
cleanest way to manage per-repo `AWS_PROFILE`, `KUBECONFIG`, secrets, or
TF_VAR_* without polluting your global shell.

## Why it matters
You may eventually have multiple AWS accounts, multiple clusters, multiple
Terraform workspaces. Hard-coding `AWS_PROFILE=obsrv` in `.zshrc` works for
one account; direnv lets you scale beyond that without conscious switching.

## How it works

Drop a `.envrc` file in any directory:
```bash
# /home/nimbus/observability/.envrc
export AWS_PROFILE=obsrv
export AWS_DEFAULT_REGION=ap-south-2
export KUBECONFIG=$HOME/.kube/config-obsrv
```

`cd` into that dir → direnv prompts you to authorize (one-time per file
change):
```
direnv: error /home/nimbus/observability/.envrc is blocked. Run `direnv allow` to approve its content.
```

Run once:
```bash
direnv allow
```

Now every time you `cd` into that dir (or any subdir), the env vars are set;
when you `cd` out, they're unset. Status shows in your prompt only on
load/unload.

## Daily commands

| Command | What |
| ------- | ---- |
| `direnv allow` | Approve the current dir's `.envrc` |
| `direnv deny` | Revoke approval |
| `direnv reload` | Re-evaluate `.envrc` |
| `direnv status` | Show current state |
| `direnv edit` | Open `.envrc` in `$EDITOR` and auto-allow on save |

## Built-in helpers in `.envrc`

direnv ships a stdlib (`stdlib.sh`). Useful entries:

```bash
# Load a specific file's exports (without sourcing all of zsh)
dotenv .env

# Add a dir to PATH
PATH_add ./bin

# Use a specific tool version (works with asdf-style)
use_node 20

# Layer secrets you don't want committed
[[ -f .envrc.local ]] && source_env .envrc.local
```

## Per-stack patterns

### Per-cluster KUBECONFIG
```bash
# /home/nimbus/observability/dev/.envrc
export KUBECONFIG=$HOME/.kube/config-dev

# /home/nimbus/observability/prod/.envrc
export KUBECONFIG=$HOME/.kube/config-prod
```

### Per-Terraform-workspace
```bash
# /home/nimbus/observability/terraform/eks/.envrc
export AWS_PROFILE=obsrv
export TF_VAR_environment=prod
export TF_VAR_region=ap-south-2
```

### Secrets without committing them
```bash
# .envrc (committed)
[[ -f .envrc.local ]] && source_env .envrc.local

# .envrc.local (gitignored)
export GITHUB_TOKEN=ghp_...
export DATADOG_API_KEY=...
```

Add `.envrc.local` to `.gitignore`.

## Common pitfalls

- **Forgetting `direnv allow` after editing.** Modify `.envrc`, get an error
  like "blocked", run `direnv allow`. (Or use `direnv edit` which auto-allows
  on save.)
- **Variables persist into subshells.** That's the point. But if you open
  a new WezTerm pane/tab from inside a direnv'd dir, it inherits the env —
  even if it `cd`s elsewhere.
- **Don't put `.envrc` in your home directory** unless you really want global
  side effects.

## Tips
- **Show what direnv exported:** `env | grep DIRENV_DIFF` (raw) or run
  `direnv status`.
- **Bypass once:** `direnv exec / <command>` runs without applying.
- **Per-repo AWS context.** A repo's `.envrc` can `export AWS_PROFILE=…` /
  `export AWS_DEFAULT_REGION=…` so you land in the right account on `cd` — no
  need to remember `asp` each time.

## See also
- [fzf.md](fzf.md) — `asp` profile picker for ad-hoc switches
