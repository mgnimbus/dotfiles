# kubectx + kubens

Two tiny binaries that replace the verbose `kubectl config use-context …` and
`kubectl config set-context --current --namespace …`.

## Why they matter
You operate across namespaces all day (mimir, loki, tempo, grafana, otel,
meta-monitoring, nginx-ingress) and possibly multiple clusters. Switching
should be one short word.

## Daily commands

### kubectx (`kx`)
| Command | What |
| ------- | ---- |
| `kx` | List contexts (current is highlighted) |
| `kx <ctx>` | Switch to `<ctx>` |
| `kx -` | Toggle to previous context |
| `kx -d <ctx>` | Delete a context |
| `kx <new>=<old>` | Rename a context |
| `kctx` (function) | fzf-driven context picker |

### kubens (`kn`)
| Command | What |
| ------- | ---- |
| `kn` | List namespaces in current context |
| `kn <ns>` | Switch active namespace |
| `kn -` | Toggle to previous namespace |

## Your namespace shortcuts

These wrap `kubens` so you don't even type `kn`:

| Alias | Switches to |
| ----- | ----------- |
| `mim` | mimir |
| `lok` | loki |
| `tmp` | tempo |
| `graf` | grafana |
| `otel` | opentelemetry-collector |
| `mm` | meta-monitoring |
| `ngx` | nginx-ingress |

So `mim` → namespace is mimir → every `k*` alias works.

## Workflow recipes

### Switch cluster + namespace fast
```bash
kctx           # fzf-pick a context (eg. arn:aws:eks:...)
mim            # → mimir namespace
kgp            # all mimir pods
klf            # tail all of them
```

### Bounce between two namespaces
```bash
mim            # working in mimir
kgs            # services
lok            # quick check loki
kn -           # back to mimir
```

### Add a new EKS cluster context
```bash
eksupd         # fzf cluster picker → calls aws eks update-kubeconfig
kctx           # switch into it
```

## Customizing the namespace shortcuts

If you onboard a new namespace, add an alias in
`~/dotfiles/zsh/aliases.zsh`:
```zsh
alias prom='kubens prometheus'
```
Commit, push, pull on Mac.

## Tips
- **`kx -` is gold.** Toggle between two contexts you're triaging across.
- **Don't set a long context_pattern**. Use `kx <old>=<new>` to rename
  noisy ARN-style contexts to short aliases (e.g., `dev`, `prod`).
- **Combine with starship.** Your prompt always shows the current context +
  namespace, so you never have to ask "where am I?"

## See also
- [k9s.md](k9s.md) — `:ctx` and `:ns` do the same inside the TUI
