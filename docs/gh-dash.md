# gh-dash

A terminal dashboard for GitHub PRs and Actions runs. Installed as a `gh`
extension — `gh dash` to launch.

## Launch
```bash
ghd       # alias = gh dash
gh dash
```

Requires `gh auth login` first (you've done this).

## Layout

By default shows two sections:
- **PRs** — open pull requests across configured filters
- **Issues** — open issues across configured filters

You can add more sections (Actions runs, review-requested, mentioned, etc.)
in the config file.

## Daily commands

| Keys | Action |
| ---- | ------ |
| `j` / `k` | Down / up |
| `h` / `l` (or `Tab`/`Shift-Tab`) | Switch between sections |
| `Enter` | Open PR/issue details |
| `o` | Open in browser |
| `c` | Checkout the PR locally |
| `d` | View diff |
| `r` | Refresh |
| `/` | Filter |
| `?` | Help |
| `q` | Quit |

## Workflow recipes

### Morning triage
```bash
ghd
```
Glance at PRs needing your review, runs that failed overnight.

### Watch CI runs
Add an "Actions" section in config (see below). Filter by `event:push branch:main`
to see what's running on main.

### Quick checkout to review
`gh dash` → highlight PR → `c` → drops you into the PR's branch locally with
a `git fetch + checkout` already done.

## Configure

`~/.config/gh-dash/config.yml` (auto-created on first run). Useful sections:

```yaml
prSections:
  - title: My PRs
    filters: is:open author:@me
  - title: Needs my review
    filters: is:open user-review-requested:@me
  - title: Observability team
    filters: is:open repo:org/observability-platform
issuesSections:
  - title: Open assigned to me
    filters: is:open assignee:@me
defaults:
  preview:
    open: true
  refetchIntervalMinutes: 30
keybindings:
  prs:
    - key: c
      command: |
        cd {{.RepoPath}} && gh pr checkout {{.PrNumber}}
```

Custom keybindings let you wire any `gh`/`git` command to a key.

## Tips
- **One repo:** `gh dash` works fine for single-repo focus too. Filter
  `repo:<owner>/<repo>` to scope.
- **Dim closed PRs:** the default already does, but you can tune in the theme.
- **Pair with the git CLI.** Use gh-dash to find the PR, `gh pr checkout <n>`
  (or the dashboard's `c`), then `gd` / `gl` and push fixes.
- **Don't replace the GitHub UI for code review.** gh-dash is great for
  triage and CI monitoring; the diff viewer is fine but not as good as web for
  threaded review.

## See also
- [delta.md](delta.md) — diff rendering for `gd` / `git log -p`
- `gh` itself: `gh pr create`, `gh run list`, `gh run watch <id>`
