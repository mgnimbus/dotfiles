# k9s

Terminal UI for Kubernetes. Browse pods, deployments, events, logs interactively
without typing kubectl.

## Launch
```bash
k9     # alias
k9s    # full
```

Opens in the current context's default namespace.

## Daily commands (inside k9s)

| Keys | Action |
| ---- | ------ |
| `:pod` | Switch view to pods (also `:dep`, `:svc`, `:cm`, `:secret`, `:node`, `:ns`, `:ctx`) |
| `:ns` | Switch namespace (or `0` for all namespaces) |
| `:ctx` | Switch context |
| `/<text>` | Filter rows in the current view |
| `Enter` | Drill into a resource |
| `l` | Logs (`s` toggle stream, `f` fullscreen, `0` all-time tail) |
| `s` | Shell into a pod |
| `d` | Describe |
| `e` | Edit (uses `$EDITOR` — yours: `code --wait`) |
| `y` | Show YAML |
| `Ctrl-d` | Delete (with confirm) |
| `Ctrl-k` | Force kill |
| `Esc` | Back |
| `:q` or `Ctrl-c` | Quit |

## When to use vs kubectl

| Task | Tool |
| ---- | ---- |
| Browsing / triage | k9s |
| Scripted / CI | kubectl |
| Multi-cluster jumps | k9s `:ctx` |
| Multi-pod log view | `stern` (k9s shows one pod at a time) |
| Quick exec into a pod | k9s `s` |
| YAML edits with diff preview | k9s `e` |

## Workflow recipes

### Triaging CrashLoopBackoff
```
k9s
:pod
:ns mimir
/CrashLoopBackoff      ← filter
Enter                  ← into pod
l                      ← logs
0                      ← tail since beginning
f                      ← fullscreen
```

### Quick exec
`k9s` → find the pod → `s` → drops you into a shell.

### Resource pressure
`:node` then sort by CPU% / Mem%. Or `:top pod` for pod-level.

### Operating on multiple resources
Mark with `Space` (multi-select) → batch-delete with `Ctrl-d`, or do other
group operations.

## Configure

`~/.config/k9s/config.yaml` is auto-created on first run. Useful tweaks:
- `clusters:` — pin frequently used contexts so they default in
- `refreshRate: 2` — default is 2s; lower it if you want snappier views

### Catppuccin Mocha skin (matches your prompt)
```bash
mkdir -p ~/.config/k9s/skins
curl -sLo ~/.config/k9s/skins/mocha.yaml \
  https://raw.githubusercontent.com/catppuccin/k9s/main/dist/mocha.yaml
```
Then in `~/.config/k9s/config.yaml`: set `skin: mocha`.

## Tips
- **Read-only mode** for production: `k9s --readOnly`. Hard guarantee against
  accidental edits/deletes.
- **Ctrl-z** spawns a sub-shell with the current resource selected — useful
  for one-off `kubectl` commands without leaving k9s.
- **Plugins** — add custom commands in `~/.config/k9s/plugin.yml`. E.g., a
  `Ctrl-l` keybind that runs `stern` on the highlighted pod.
- **`?` from any view** shows the keymap for that view.

## See also
- [stern.md](stern.md) — k9s pairs naturally with stern for multi-pod logs
- [kubectx-kubens.md](kubectx-kubens.md)
