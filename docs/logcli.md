# logcli

Loki's CLI — query LogQL from the terminal. The historical complement to
`stern` (which is real-time only).

## Why it matters
You run Loki. When you need logs from yesterday, last week, or across multiple
clusters, you need LogQL. Grafana's UI works but is slow for iterative
exploration; logcli is faster and pipeline-friendly.

## Setup

logcli needs to know how to talk to your Loki. Set in `~/.zshrc.local`
(machine-specific):

```bash
export LOKI_ADDR='https://loki.your-domain.example'
# If protected by basic auth:
export LOKI_USERNAME='...'
export LOKI_PASSWORD='...'
# If Loki is multi-tenant:
export LOKI_ORG_ID='tenant-a'
# If you use a port-forward:
# export LOKI_ADDR='http://localhost:3100'
```

Or pass per-call: `logcli --addr=http://localhost:3100 query …`

## Daily commands

| Command | What |
| ------- | ---- |
| `logcli labels` | List label names |
| `logcli labels <name>` | List values for a label |
| `logcli query '<logql>'` | One-shot query (default last 1h) |
| `logcli query --since=24h '<logql>'` | Custom time window |
| `logcli query --from=2026-05-08T10:00:00Z --to=...` | Absolute window |
| `logcli query --tail '<logql>'` | Live tail |
| `logcli query --limit=5000 '<logql>'` | Bigger result cap |
| `logcli query -o jsonl '<logql>'` | JSONL output |
| `logcli series '{namespace="mimir"}'` | Show distinct label sets |

Your wrapper:
```zsh
lq '{namespace="mimir"} |= "error"' 2     # last 2h
```

## LogQL primer (just enough)

```
{label1="value", label2=~"regex"} |= "literal" != "exclude" | json | line_format "{{.msg}}"
```

| Construct | Meaning |
| --------- | ------- |
| `{...}` | Label selector (mandatory) |
| `\|=` | Contains literal |
| `\|~` | Contains regex (`(?i)error` for case-insensitive) |
| `!=` / `!~` | Exclude |
| `\| json` | Parse JSON, expose fields |
| `\| logfmt` | Parse logfmt, expose fields |
| `\| line_format "..."` | Reformat output |
| `\| pattern "<_> caller=<caller> level=<level> ..."` | Lightweight parsing |
| `count_over_time(... [5m])` | Metric range query |
| `rate({...} \|= "error" [1m])` | Errors per second |

## Workflow recipes

### "How many 5xx in nginx-ingress in the last hour?"
```bash
lq 'sum(count_over_time({namespace="nginx-ingress"} |~ "(?i)\"5\\d\\d\"" [1h]))' 1
```

### "Find pods that logged an OOMKilled message in last 24h"
```bash
lq '{cluster="dev"} |~ "OOMKilled" | json | line_format "{{.pod}}"' 24 \
  | sort -u
```

### "Errors in mimir distributor, narrowed by request_id"
```bash
lq '{app="mimir-distributor"} |= "error" | json | line_format "{{.request_id}}: {{.msg}}"' 6
```

### Tail live (alternative to stern when you want LogQL filtering)
```bash
logcli query --tail '{namespace="loki"} |= "error"'
```

### Export to file for grep / jq later
```bash
logcli query --since=12h --limit=20000 -o jsonl \
  '{namespace="otel-collector"}' > /tmp/otel-12h.jsonl
jq 'select(.level=="error")' /tmp/otel-12h.jsonl | head -20
```

### Compare label cardinality (for tuning ingestion)
```bash
logcli series --since=1h '{namespace="mimir"}' | wc -l
logcli labels '__name__' | head        # in mimir/Cortex tenant
```

## Tips
- **Use stern for live; logcli for history.** They're complementary.
- **`--limit` defaults are conservative** (5000 default in newer versions, 100
  in older). Bump for thorough sweeps.
- **Time format flexibility:** `--since=15m`, `--since=2h30m`, ISO 8601 with
  `--from`/`--to`.
- **When you craft a complex query for an investigation, save it in
  `runbooks/queries.md`** so future-you doesn't reinvent.
- **`--quiet`** suppresses progress messages — useful when piping.

## Pairing with Claude

Claude is good at translating English to LogQL:
> "Draft a LogQL query for HTTP 5xx in nginx-ingress namespace for the past 1h, grouped by ingress."

Paste the result into `lq`.

## See also
- [stern.md](stern.md) — live multi-pod tailing
- LogQL docs: <https://grafana.com/docs/loki/latest/query/>
