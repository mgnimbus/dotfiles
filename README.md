# dotfiles

Cross-platform terminal/shell setup for AWS + EKS + Terraform + Grafana LGTM
observability work. Same configs run identically on **macOS** and **WSL2 (Ubuntu)**.

Designed to be lean and opinionated — no tool-collector syndrome.

---

## 📖 Tool guides

Per-tool how-to + workflow recipes are in [`docs/`](docs/README.md). Start there
if a tool is unfamiliar:

- **[stack-overview.md](docs/stack-overview.md)** — what zsh/WezTerm/Ghostty/tmux/starship are; the layered stack explained
- **[changes.md](docs/changes.md)** — what changed in this migration; backup paths; old→new alias map
- **[claude-code.md](docs/claude-code.md)** — Claude Code CLI workflows + memory + slash commands
- **[tmux.md](docs/tmux.md)** • **[wezterm.md](docs/wezterm.md)** • **[starship.md](docs/starship.md)**
- **[k9s.md](docs/k9s.md)** • **[stern.md](docs/stern.md)** • **[kubectx-kubens.md](docs/kubectx-kubens.md)** • **[kubecolor.md](docs/kubecolor.md)**
- **[lazygit.md](docs/lazygit.md)** • **[gh-dash.md](docs/gh-dash.md)** • **[delta.md](docs/delta.md)**
- **[shell-replacements.md](docs/shell-replacements.md)** • **[fzf.md](docs/fzf.md)** • **[direnv.md](docs/direnv.md)**
- **[granted.md](docs/granted.md)** • **[terraform-tools.md](docs/terraform-tools.md)** • **[logcli.md](docs/logcli.md)** • **[neovim.md](docs/neovim.md)**

---

## Layout

| Path                          | Purpose                                                                                         |
| ----------------------------- | ----------------------------------------------------------------------------------------------- |
| `zsh/.zshrc`                  | Shell entrypoint — `brew shellenv`, plugins, history, fzf theme, tool inits                     |
| `zsh/aliases.zsh`             | `k*`/`tf*`/`g*`/`gh*` aliases + 7 namespace switches (`mim`, `lok`, `tmp`, `graf`, `otel`, `mm`, `ngx`) |
| `zsh/functions.zsh`           | fzf-driven helpers (`kctx`, `kshell`, `klogs`, `asp`, `aslogin`, `eksupd`, `lq`, `fe`, `rgo`, `rm_tf_lock`) |
| `starship/starship.toml`      | Catppuccin Mocha — directory, git, k8s context, AWS profile, terraform workspace                |
| `tmux/.tmux.conf`             | `C-a` prefix, vim nav, resurrect/continuum, status bar showing AWS profile + k8s context        |
| `wezterm/.wezterm.lua`        | GPU-accelerated WezTerm config — Windows (auto-launches WSL) + macOS native                     |
| `claude/CLAUDE.md`            | Personal Claude Code conventions (links to `~/.claude/CLAUDE.md`)                               |
| `install.sh`                  | One-shot bootstrap (idempotent) for macOS or WSL2                                               |

---

## Tooling stack

**Shell:** zsh, starship, tmux, fzf, fzf-tab, ripgrep, fd, bat, eza, zoxide, delta, direnv, jq, yq

**Kubernetes:** kubectl, kubectx, kubens, stern, k9s, kubecolor, helm

**AWS:** aws v2, granted (`assume`)

**Terraform:** terraform (hashicorp tap), tflint, terraform-docs

**Git/GitHub:** git, gh, lazygit, gh-dash (gh extension)

**Observability (LGTM):** logcli (Loki LogQL CLI)

**Editor:** neovim for terminal-side edits, VSCode for code authoring

---

## Quick install — macOS (work laptop)

```bash
git clone https://github.com/<you>/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

That's it. The script:
- Installs Homebrew if missing
- Taps `grafana/grafana`, `common-fate/granted`, `hashicorp/tap`
- Installs all formulae + WezTerm cask + JetBrainsMono Nerd Font cask
- Symlinks every config into `$HOME`
- Clones tpm (tmux plugin manager)
- Installs `gh-dash` if `gh` is already authed (else prints a hint)

After it finishes:
```bash
gh auth login                       # if not already authed
gh extension install dlvhdr/gh-dash # only if install.sh skipped it
exec zsh
```

Then open tmux once and press `Ctrl-a` followed by `Shift-i` — that's tpm
fetching `tmux-resurrect`, `tmux-continuum`, `tmux-yank`, and `tmux-sensible`.

---

## Quick install — WSL2 (Windows)

Same script, same commands. Install Linuxbrew first if missing:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
# follow the post-install hint to add brew to PATH
git clone https://github.com/<you>/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

WezTerm itself runs **on the Windows side** (not inside WSL) and connects into
WSL via `default_domain = 'WSL:Ubuntu'` (already set in the lua config). Two
things to do on Windows:

1. Install WezTerm from <https://wezfurlong.org/wezterm/install/windows.html>
2. Install the JetBrainsMono Nerd Font system-wide
   (<https://www.nerdfonts.com/font-downloads>)
3. Copy `wezterm/.wezterm.lua` to `%USERPROFILE%\.wezterm.lua` (or symlink with
   `mklink /H` if you keep the dotfiles repo on the Windows side too).

---

## Day-to-day conventions

**AWS profile/region defaults** are `obsrv` / `ap-south-2`. Override per-machine
in `~/.zshrc.local` (gitignored), e.g.:

```zsh
export AWS_PROFILE=other-profile
export AWS_DEFAULT_REGION=us-west-2
```

**Namespace switching.** Type one of these to switch the active kubens, then
run universal `k*` commands:

```
mim   → kubens mimir
lok   → kubens loki
tmp   → kubens tempo
graf  → kubens grafana
otel  → kubens opentelemetry-collector
mm    → kubens meta-monitoring
ngx   → kubens nginx-ingress
```

So `mim && kgp` lists Mimir pods. `lok && klf` tails Loki across all pods via
stern. No more namespace-bound aliases like `kgpotel`, `kdpm`, `kdpl`.

**Logs.** Three layers depending on what you need:

| Command                      | What it does                                  |
| ---------------------------- | --------------------------------------------- |
| `klf <selector>`             | Stern: live multi-pod tail in current ns      |
| `klogs`                      | fzf-pick a workload, then stern-tail it       |
| `lq '{namespace="x"}' [hrs]` | LogQL via logcli (historical, cross-pod)      |

**AWS auth.** SSO-first; `aws-vault` is intentionally not used.

| Command            | What it does                                  |
| ------------------ | --------------------------------------------- |
| `aslogin <profile>` | `aws sso login` + `export AWS_PROFILE`        |
| `asp`              | fzf profile picker; auto-runs SSO if needed   |
| `awsid`            | `aws sts get-caller-identity`                 |
| `awswho`           | quick "profile=X region=Y"                    |

**EKS.**

| Command                    | What it does                                  |
| -------------------------- | --------------------------------------------- |
| `kc <cluster> [region]`    | `aws eks update-kubeconfig` w/ region default |
| `eksupd`                   | fzf cluster picker for the active profile     |
| `kctx`                     | fzf kubectx switch                            |

**Terraform plan with diff highlighting.**

```bash
tfpd                              # = terraform plan -no-color | delta
```

**Git.** lazygit (`lg`) is the primary interface. CLI fallbacks: `gs`, `gd`,
`gl`, `gch`. `gh dash` (alias `ghd`) is the GitHub Actions / PR dashboard.

---

## What changed vs the previous setup

- **25+ namespace-bound kubectl aliases collapsed** into 7 namespace switches +
  universal `k*` aliases. Switch namespace once; commands stay the same. Less
  to memorize, less mental tax.
- `kc` no longer hardcodes `ap-south-2` — it's a function that defaults to
  `$AWS_DEFAULT_REGION`.
- `HISTSIZE` 5000 → 100000.
- `thefuck` removed (unused).
- `aws-conf` typo (`configconfig`) → `config`.
- Plugins moved from hard-coded Linuxbrew paths to `$(brew --prefix)` resolution
  → portable across macOS arm64 (`/opt/homebrew`) and Linuxbrew
  (`/home/linuxbrew/.linuxbrew`).
- Added `direnv`, `delta`, `lazygit`, `stern`, `k9s`, `kubecolor`, `kubectx`,
  `kubens`, `logcli`, `granted`, `tflint`, `terraform-docs`, `nvim`.
- Added Catppuccin-themed tmux config + WezTerm config so the same setup
  reproduces on macOS via a single `install.sh` run.

---

## Local overrides

`~/.zshrc.local` is sourced last and is gitignored. Use it for machine-specific
secrets / env vars / aliases that shouldn't be in the repo.

```zsh
# example ~/.zshrc.local
export GITHUB_TOKEN=...
export AWS_PROFILE=work-prod
alias k-prod='kubectx prod-cluster'
```

---

## Updating

```bash
cd ~/dotfiles
git pull
./install.sh   # idempotent; will only install missing things
```

Edit a config? It lives in this repo (your `~/.zshrc` is a symlink). Commit and push:

```bash
cd ~/dotfiles
git add zsh/.zshrc
git commit -m "tweak history options"
git push
```

Pull on the other machine. Done.
