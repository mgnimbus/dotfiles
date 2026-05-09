# stern

Multi-pod log tailing. Tail logs across all pods matching a label/selector,
with each line colored by pod. Replaces `kubectl logs` for any non-trivial use.

## Why it matters
LGTM components are all replicated (Loki, Mimir, Tempo, Grafana). When
ingestion looks broken, you need logs across all pods of a deployment in real
time, color-coded so you can tell streams apart. `kubectl logs -f` shows one
pod at a time. stern shows them all.

## Daily commands

| Command | What it does |
| ------- | ------------ |
| `stern <pod-prefix>` | Tail every pod whose name starts with `<pod-prefix>` |
| `stern -l app=loki` | By label |
| `stern -n loki .*` | All pods in namespace |
| `stern --tail 100 <name>` | Last 100 lines first (your `klf` alias does this) |
| `stern --since 10m <name>` | Last 10 minutes |
| `stern -A <name>` | All namespaces |
| `stern --include "ERROR\|WARN" <name>` | Filter |
| `stern --exclude "healthcheck" <name>` | Drop noise |
| `stern --container nginx <pod>` | Specific container in multi-container pod |
| `stern <name> -o json` | JSON output (pipe into `jq`) |
| `stern --color always <name> \| less -R` | Page through with colors preserved |

Your aliases:
- `klf` = `stern --tail 100`
- `klogs` (function) = fzf-pick a workload, then stern with `--tail 200 --since 10m`

## Workflow recipes

### "Why is loki ingestion failing?"
```bash
lok                    # → kubens loki
klf -l app=loki-write  # tail all writers
```
You'll see lines from `loki-write-0`, `loki-write-1`, `loki-write-2`
interleaved and color-coded.

### Watch only errors across an entire stack
```bash
stern -A . --include "(?i)error"   # case-insensitive ERROR pattern, all pods
```

### Tail from a specific deployment quickly
```bash
klogs   # → fzf-pick deploy/sts/ds, auto-stern
```

### Filter out noisy lines
```bash
stern -n nginx-ingress . --exclude "healthz|metrics"
```

### Diff time windows
```bash
stern --since 1h <name> > before.log
# something happens
stern --since 5m <name> > after.log
diff <(grep ERROR before.log) <(grep ERROR after.log)
```

## When to use vs alternatives

| Tool | Use when |
| ---- | -------- |
| `stern` | Live multi-pod tailing; recent windows (minutes/hours) |
| `kubectl logs` | One pod, scripted, simple |
| `logcli` | Historical / cross-cluster (data already in Loki); LogQL filters |
| `k9s` | Single-pod follow inside the TUI |

stern is for the **immediate present** — what's happening right now across
the replicas. logcli is for **history** stored in Loki.

## Tips
- **`--max-log-requests`** — by default stern limits to 50 concurrent log
  streams. For high-replica apps (`loki-ingester` with 12 pods etc.), bump:
  `stern --max-log-requests 100 -l app=loki`.
- **Combine with `--since 0s`** to get only new lines (no backfill).
- **Use regex carefully** — pod-prefix matches via regex. `stern .` = all pods.
- **JSON pipeline:** `stern -o json <name> | jq 'select(.message | test("error"))'`

## See also
- [logcli.md](logcli.md) — historical logs from Loki
- [k9s.md](k9s.md) — `Ctrl-z` from k9s to stern the highlighted pod
