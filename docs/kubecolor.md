# kubecolor

Drop-in `kubectl` wrapper that adds color to output. Zero workflow change.

## Why it matters
`kubectl get pods` becomes scannable at a glance — `Running` is green,
`CrashLoopBackoff` is red, `Pending` is yellow. Saves seconds on every command;
adds up.

## How it's wired

In `aliases.zsh`:
```zsh
command -v kubecolor >/dev/null && {
  alias kubectl='kubecolor'
  compdef kubecolor=kubectl
}
```

So `kubectl` (and your alias `k`) transparently routes through kubecolor when
output is to a TTY, and falls back to plain when piped (so JSON/yaml stays
machine-parseable).

## Daily usage
Same as kubectl. There is nothing new to learn.

```bash
k get pods
k describe pod <name>
k get events --sort-by=.lastTimestamp
```

## When color helps most

- `k get pods` — Running/Pending/CrashLoop differentiated
- `k describe pod` — section headers stand out
- `k get events` — Warning vs Normal color-coded
- `k get nodes` — Ready vs NotReady

## Tips
- **No effect on piped output:** `k get pods | grep ...` works as before.
- **Force colors:** `kubecolor --force-colors get pods | less -R` if you want
  colored output through a pager.
- **Theme:** edit `~/.kube/color.yaml` if defaults clash with your terminal
  scheme. Default works well with Catppuccin Mocha.

## See also
- [k9s.md](k9s.md) — for browsing instead of repeated kubectl invocations
