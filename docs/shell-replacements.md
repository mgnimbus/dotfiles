# Shell replacements: eza, bat, zoxide

Drop-in replacements for `ls`, `cat`, and `cd`. Each is small individually but
together they reshape day-to-day navigation.

## eza (replaces `ls`)

Modern `ls` with git status, icons, tree mode, and color.

### Aliases (already configured)
| Alias | Effect |
| ----- | ------ |
| `ls` | `eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions` (slim view) |
| `ll` | `eza -la --git --group-directories-first --icons=always` (full detail) |
| `lt` | `eza --tree --level=2 --icons=always` (tree, 2 levels) |

### Useful flags ad hoc
```bash
eza -la --git              # full details + git status column
eza --tree --level=3       # 3-level tree
eza --sort=size --reverse  # biggest first
eza -la --total-size       # show directory sizes recursively (slow on huge trees)
eza --git-ignore           # respect .gitignore
```

### Tips
- **`--git` column** — ` M` = modified, `??` = untracked, ` ` = clean. Quick repo state at a glance.
- **Don't replace `ls` in scripts** — eza output isn't fully POSIX. Your alias
  only affects interactive shell, so scripts using `/bin/ls` are safe.

---

## bat (replaces `cat`)

`cat` with syntax highlighting, line numbers, git diff column.

### Alias (already configured)
| Alias | Effect |
| ----- | ------ |
| `cat` | `bat --paging=never` |

### Daily usage
```bash
cat values.yaml                # syntax-highlighted YAML
bat -n some.go                 # show line numbers explicitly
bat --line-range 50:80 file    # only lines 50-80
bat -p file                    # plain (no decorations) — useful for piping
bat -A file                    # show non-printable characters
diff a b | bat -l diff         # syntax-highlight a diff piped in
```

### Theme
`BAT_THEME='Catppuccin Mocha'` is already exported. List themes with `bat --list-themes`.

### Tips
- **Use as a pager:** `export MANPAGER="sh -c 'col -bx | bat -l man -p'"` for
  syntax-highlighted man pages.
- **Use as fzf preview:** already set in your `FZF_CTRL_T_OPTS`.

---

## zoxide (replaces `cd`)

Smarter `cd` that learns your frequently-visited directories.

### Configuration
Initialized as `cd` (overrides bare `cd`). Tracks where you go.

### Daily usage
```bash
cd ~/observability/terraform/modules/eks   # full path the first time
cd terraform                               # later, "terraform" alone matches
cd eks                                     # shorter still
cd modu eks                                # multi-token; matches if all are subpaths
```

| Command | What |
| ------- | ---- |
| `cd <token>` | Jump to highest-ranked match |
| `cd <token> <token>` | Multi-token match |
| `cd -` | Go back to previous directory (zsh built-in, still works) |
| `cdi` | Interactive picker (fzf list of all known dirs) |
| `zoxide query --list` | Dump the database |
| `zoxide remove <path>` | Forget a path |

### Tips
- **First visit primes the cache.** Visit a path once with the full path,
  then jump there with a token afterward.
- **Don't `cd ../..`** — `cd <project-root-name>` is faster.
- **Prefer `cdi`** over typing if you've forgotten the token.
- **Database** lives at `~/.local/share/zoxide/db.zo`. It's just a binary
  ranked list — safe to delete to reset.

## See also
- [fzf.md](fzf.md) — `cdi` uses fzf as the picker
