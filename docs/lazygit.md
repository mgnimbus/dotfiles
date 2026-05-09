# lazygit

Full-screen terminal git client. The single biggest productivity multiplier
in your toolchain — replaces dozens of `git add`/`git commit`/`git rebase` keystrokes.

## Launch
```bash
lg     # alias
lazygit
```

## Layout

Five panels (all reachable with number keys 1-5 or arrow keys):

```
┌────────────────────┬──────────────────────────┐
│ Status (1)         │                          │
│ Files (2)          │                          │
│ Branches (3)       │  Diff / log preview      │
│ Commits (4)        │                          │
│ Stash (5)          │                          │
└────────────────────┴──────────────────────────┘
```

`Tab` cycles panels; `Esc` always pops back.

## Daily commands

### Files panel (2)
| Keys | Action |
| ---- | ------ |
| `Space` | Stage / unstage file |
| `a` | Stage all |
| `d` | Discard changes (with confirm) |
| `Enter` | Drill into hunks; stage individual hunks/lines |
| `e` | Edit in `$EDITOR` |
| `i` | Add to .gitignore |
| `c` | Commit (opens a popup; `M` for "no edit", `A` for amend) |

### Inside a hunk view
| Keys | Action |
| ---- | ------ |
| `Space` | Stage current hunk / line |
| `d` | Discard current hunk / line |
| `j`/`k` | Next / prev change |
| `v` | Range-select lines for partial staging |

### Branches panel (3)
| Keys | Action |
| ---- | ------ |
| `Space` | Checkout |
| `n` | New branch |
| `M` | Merge |
| `r` | Rebase |
| `d` | Delete |
| `R` | Rename |

### Commits panel (4)
| Keys | Action |
| ---- | ------ |
| `Enter` | Show diff |
| `r` | Reword |
| `e` | Interactive rebase: edit |
| `s` | Squash into previous |
| `f` | Fixup into previous |
| `d` | Drop |
| `g` | Reset to this commit (asks soft/hard/mixed) |
| `c` | Cherry-pick |

### Global
| Keys | Action |
| ---- | ------ |
| `?` | Help (context-aware) |
| `q` | Quit |
| `:` | Custom command |
| `+` / `-` | Git pull / push |
| `P` | Push (capital) |

## Workflow recipes

### Commit a subset of changes
1. `lg`
2. Files panel → `Enter` on a file
3. `Space` to stage individual hunks
4. `Esc` back to files
5. `c` → write message → confirm

### Rebase to clean up commits before PR
1. Commits panel
2. Find the parent of your branch in the log
3. `e` to mark commits to edit, `s` to squash into parent, `f` to fixup, `r`
   to reword
4. `m` to start rebase / continue when prompted

### Resolve a merge conflict
1. `lg` shows conflicts in the Files panel
2. `Enter` on the conflicted file → use `1` (pick top), `2` (pick bottom),
   `b` (pick both), or open in editor with `e`
3. `Space` to mark resolved
4. Back to commits, finish merge

### Stash like a pro
1. `s` from anywhere → stash with message
2. Stash panel (5) → `g` to apply, `d` to drop, `Space` to checkout into a
   new branch from the stash

## Tips
- **Configure `git delta`:** lazygit picks up your `~/.gitconfig`'s pager
  automatically. Diffs render syntax-highlighted via delta.
- **Custom commands** in `~/.config/lazygit/config.yml` — e.g., a key for
  `git push --force-with-lease`.
- **Don't fight it for trivial commits.** `git commit -am "..."` from CLI is
  still faster for one-line changes. lazygit shines for partial staging,
  rebases, and conflict resolution.
- **Start small.** Use it for staging hunks first; add rebase workflows once
  you're comfortable.

## See also
- [delta.md](delta.md) — better diffs (lazygit pipes diffs through delta if
  configured)
- [gh-dash.md](gh-dash.md) — for PR-side workflows after the commit
