# Starship

Cross-shell prompt. Single TOML config, fast, language-agnostic, Nerd Font icons.

## What you see

**Left side (`format`):**
```
<dir> <git_branch>(<git_status>) ❯
```

**Right side (`right_format`):**
```
☸ <k8s-context>(<namespace>)  󰅟 <aws-profile>  󱁢 <terraform-workspace>  in <cmd_duration>
```

The right side updates as you `cd`, switch contexts, or set `AWS_PROFILE`.
The `cmd_duration` block only renders for commands taking >1.5s.

## Module-level controls

Edit `~/dotfiles/starship/starship.toml` (your `~/.config/starship/starship.toml`
is a symlink). Reload by typing `exec zsh` or just open a new prompt.

| Module | What it shows | When |
| ------ | ------------- | ---- |
| `directory` | `cwd` (truncated to repo if in a git repo) | always |
| `git_branch` | branch name + remote-tracking | inside a git repo |
| `git_status` | dirty/clean indicators | inside a git repo |
| `kubernetes` | k8s context + namespace | inside a dir with `k8s/`/`Chart.yaml` etc. or always (yours: always) |
| `aws` | profile (region after) | when `$AWS_PROFILE` is set |
| `terraform` | workspace | inside a Terraform dir |
| `cmd_duration` | execution time | command took ≥1.5s |
| `character` | the `❯` prompt indicator | always |

## Context aliases

Your config has one aliased context:
```toml
contexts = [
  { context_pattern = "arn:aws:eks:ap-south-2:058264194719:cluster/meda-dev-.*-eksdemotest",
    style = "teal", context_alias = "nimbus", symbol = "󱃾 " },
]
```

So your noisy ARN displays as `󱃾 nimbus`. Add more entries as you onboard
clusters.

## Adjustments you'll likely want

**Shorter cmd_duration trigger:** drop `min_time` to e.g. `500` (ms) if you
want timing on more commands.

**More directory context:** raise `truncation_length` or set `truncate_to_repo = false`
to always show full paths.

**Disable a module:** under any `[<module>]` block, add `disabled = true`.

## Cross-shell parity

The same `starship.toml` works in zsh (your case), bash, fish, PowerShell,
nushell. If you SSH into a server with bash, `eval "$(starship init bash)"`
in your `.bashrc` and the same prompt renders.

## Performance

If a future module ever feels slow, `command_timeout = 1000` (ms) is set in
your config — modules that exceed it are skipped silently rather than blocking
the prompt. Tune up/down as needed.

## See also
- Starship docs: <https://starship.rs/config/>
- Catppuccin palette already inlined in your config
