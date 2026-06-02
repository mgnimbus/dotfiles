# VS Code

Tracked, minimal VS Code config for AWS / Terraform / Kubernetes / observability
work. `EDITOR` and `VISUAL` are `code --wait`, so `git commit`, `kubectl edit`,
etc. open VS Code and block until you close the tab.

Files in the repo:
- `vscode/settings.json` — user settings (JSONC; comments allowed)
- `vscode/extensions.txt` — one extension ID per line; `#` comments ignored

## Install

`install.sh` runs `install_vscode()` automatically. It:
1. Symlinks `vscode/settings.json` → the platform User dir
   (`~/.config/Code/User/` on Linux, `~/Library/Application Support/Code/User/`
   on macOS).
2. Runs `code --install-extension <id> --force` for each line of
   `extensions.txt`.

Run it standalone anytime:
```bash
cd ~/dotfiles && ./install.sh        # idempotent
```

### WSL2 / Remote-WSL caveat
If you run VS Code **on Windows** and edit WSL files via **Remote-WSL**, the
Linux-side symlink at `~/.config/Code/User/settings.json` is *not* read by the
Windows UI. Either:
- copy `vscode/settings.json` to `%APPDATA%\Code\User\settings.json` on Windows, **or**
- paste its contents into the Remote-WSL machine settings.

`code --install-extension` *does* work through Remote-WSL (extensions install
into the WSL remote), so the extension list applies either way.

## The extension set (and why each earns its place)

| Extension | Why |
|---|---|
| `hashicorp.terraform` | TF syntax, `fmt`, `validate`, plan integration |
| `ms-kubernetes-tools.vscode-kubernetes-tools` | cluster explorer, manifest schemas, Helm |
| `redhat.vscode-yaml` | YAML lint + Kubernetes/Helm schema validation |
| `tamasfe.even-better-toml` | `starship.toml`, other TOML |
| `amazonwebservices.aws-toolkit-vscode` | profiles, CloudWatch logs, ECS/Lambda |
| `ms-vscode-remote.remote-wsl` | edit WSL files natively from Windows |
| `ms-azuretools.vscode-docker` | Dockerfile / compose authoring |
| `editorconfig.editorconfig` | honor `.editorconfig` |
| `catppuccin.catppuccin-vsc` (+ `-icons`) | match the terminal's Catppuccin Mocha |

**Deliberately excluded** to avoid bloat: multiple AI assistants, language packs
you don't use, GitLens (git lives in the terminal here — `gh`, `gd`, `gl`), and
theme collections beyond Catppuccin.

## Key settings (in `settings.json`)
- JetBrainsMono Nerd Font + ligatures (editor **and** integrated terminal)
- `terminal.integrated.defaultProfile` = `zsh`
- `editor.formatOnSave` with per-language formatters (terraform, yaml, toml)
- `*.tf` / `*.tfvars` / `*.hcl` → terraform language
- Catppuccin Mocha theme + icons
- Telemetry off; minimap off; trim trailing whitespace + final newline

## Add an extension
Append the ID to `vscode/extensions.txt` (with a short `# why` comment), then
re-run `./install.sh`. Keep the list lean.

## See also
- [wezterm.md](wezterm.md) — the terminal side
- [terraform-tools.md](terraform-tools.md) — `tflint`, `terraform-docs`
