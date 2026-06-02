# dotfiles

Cross-platform terminal/shell setup for AWS + EKS + Terraform + Grafana LGTM
observability work. Same configs run identically on **macOS** and **WSL2 (Ubuntu)**.

Designed to be lean and opinionated — no tool-collector syndrome.

---

## 📖 Tool guides

Per-tool how-to + workflow recipes are in [`docs/`](docs/README.md). Start there
if a tool is unfamiliar:

- **[stack-overview.md](docs/stack-overview.md)** — what zsh/WezTerm/starship are; the layered stack explained
- **[changes.md](docs/changes.md)** — what changed in this migration; backup paths; old→new alias map
- **[claude-code.md](docs/claude-code.md)** — Claude Code CLI workflows + memory + slash commands
- **[wezterm.md](docs/wezterm.md)** • **[starship.md](docs/starship.md)** • **[vscode.md](docs/vscode.md)**
- **[k9s.md](docs/k9s.md)** • **[stern.md](docs/stern.md)** • **[kubectx-kubens.md](docs/kubectx-kubens.md)**
- **[gh-dash.md](docs/gh-dash.md)** • **[delta.md](docs/delta.md)** • **[shell-replacements.md](docs/shell-replacements.md)**
- **[fzf.md](docs/fzf.md)** • **[direnv.md](docs/direnv.md)** • **[terraform-tools.md](docs/terraform-tools.md)** • **[logcli.md](docs/logcli.md)**

---

## Layout

| Path                          | Purpose                                                                                         |
| ----------------------------- | ----------------------------------------------------------------------------------------------- |
| `zsh/.zshrc`                  | Shell entrypoint — `brew shellenv`, plugins, history, fzf theme, tool inits                     |
| `zsh/aliases.zsh`             | `k*`/`tf*`/`g*`/`gh*` aliases + 7 namespace switches (`mim`, `lok`, `tmp`, `graf`, `otel`, `mm`, `ngx`) |
| `zsh/functions.zsh`           | fzf-driven helpers (`kctx`, `kshell`, `klogs`, `asp`, `aslogin`, `eksupd`, `lq`, `rm_tf_lock`)  |
| `starship/starship.toml`      | Catppuccin Mocha — directory, git, k8s context, AWS profile, terraform workspace                |
| `wezterm/.wezterm.lua`        | GPU WezTerm + **multiplexer** (leader `Ctrl-a`), background image, Windows→WSL + macOS native   |
| `wezterm/assets/`             | Background image(s); symlinked to `~/.wezterm-assets` by `install.sh`                           |
| `vscode/`                     | Tracked VS Code `settings.json` + `extensions.txt` (minimal IaC/k8s/AWS set)                    |
| `claude/CLAUDE.md`            | Personal Claude Code conventions (links to `~/.claude/CLAUDE.md`)                               |
| `install.sh`                  | One-shot bootstrap (idempotent) for macOS or WSL2                                               |

---

## Tooling stack

**Shell:** zsh, starship, fzf, fzf-tab, ripgrep, fd, bat, eza, zoxide, delta, direnv, jq, yq

**Terminal / multiplexer:** WezTerm (GPU-accelerated; built-in multiplexer — replaces tmux)

**Kubernetes:** kubectl, kubectx, kubens, stern, k9s, helm

**AWS:** aws v2 (SSO-first)

**Terraform:** terraform (hashicorp tap), tflint, terraform-docs

**Git/GitHub:** git, gh, gh-dash (gh extension)

**Observability (LGTM):** logcli (Loki LogQL CLI)

**Editor:** VS Code (`code --wait`); tracked config in `vscode/`

---

## Quick install — macOS (work laptop)

```bash
git clone https://github.com/<you>/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

That's it. The script:
- Installs Homebrew if missing
- Taps `grafana/grafana`, `hashicorp/tap`
- Installs all formulae + WezTerm cask + JetBrainsMono Nerd Font cask
- Symlinks every config into `$HOME` (incl. VS Code `settings.json` + `~/.wezterm-assets`)
- Installs the VS Code extension set (if the `code` CLI is present)
- Installs `gh-dash` if `gh` is already authed (else prints a hint)

After it finishes:
```bash
gh auth login                       # if not already authed
gh extension install dlvhdr/gh-dash # only if install.sh skipped it
exec zsh
```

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
WSL via `default_domain = 'WSL:Ubuntu'` (already set in the lua config). A few
things to do on Windows:

1. Install WezTerm from <https://wezfurlong.org/wezterm/install/windows.html>
2. Install the JetBrainsMono Nerd Font system-wide
   (<https://www.nerdfonts.com/font-downloads>)
3. Copy `wezterm/.wezterm.lua` to `%USERPROFILE%\.wezterm.lua` (or symlink with
   `mklink /H` if you keep the dotfiles repo on the Windows side too).
4. Copy `wezterm/assets\` to `%USERPROFILE%\.wezterm-assets\` so the background
   image resolves (the config degrades gracefully if it's missing).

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

**Git.** CLI-first: `gs` (status), `gd` (diff), `gl` (graph log), `gco`/`gcb`
(checkout / new branch), `gcam` (commit -a -m), `gsync` (pull --rebase). `gh dash`
(alias `ghd`) is the GitHub Actions / PR dashboard; `ghpr` opens a PR.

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
- Plugins moved from hard-coded Linuxbrew paths to a resolved `$BREW_PREFIX`
  → portable across macOS arm64 (`/opt/homebrew`) and Linuxbrew
  (`/home/linuxbrew/.linuxbrew`).
- Added `direnv`, `delta`, `stern`, `k9s`, `kubectx`, `kubens`, `logcli`,
  `tflint`, `terraform-docs` so the same setup reproduces on macOS via a single
  `install.sh` run.

### Round 2 — DevOps optimization pass

- **tmux removed; WezTerm is now the multiplexer.** Leader = `Ctrl-a` (same
  muscle memory). Native panes/tabs/workspaces + `resurrect.wezterm` replace
  `tmux-resurrect`/`continuum`. See [wezterm.md](docs/wezterm.md).
- **Trimmed unused tools:** `kubecolor`, `granted`, `lazygit`, `neovim` dropped
  (git CLI + `gh` are the git interface now; `EDITOR=code --wait`).
- **WezTerm background image** (`wezterm/assets/`) with `Ctrl-Shift-B` /
  `Ctrl-Shift-O` toggles, plus `animation_fps=1`.
- **VS Code config is now tracked** (`vscode/settings.json` + `extensions.txt`,
  symlinked by `install.sh`). See [vscode.md](docs/vscode.md).
- **Startup:** removed the redundant runtime `brew --prefix` subprocess (~51 → ~44 ms).
- **`fe`/`rgo` helpers and `lg`/`vi` aliases removed** (unused). See
  [changes.md](docs/changes.md) for the full before/after.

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