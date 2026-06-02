#!/usr/bin/env bash
# install.sh — bootstrap dotfiles on macOS or WSL2/Linux
# Usage: ./install.sh
# Idempotent: re-running is safe.
set -euo pipefail

DOTS="${DOTS:-$HOME/dotfiles}"
OS="$(uname -s)"

log()  { printf '\033[1;34m›\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m‼\033[0m %s\n' "$*"; }

ensure_brew() {
  if command -v brew >/dev/null 2>&1; then return; fi
  log "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if   [[ -x /opt/homebrew/bin/brew              ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi
}

install_brew_packages() {
  log "Adding taps..."
  brew tap grafana/grafana       2>/dev/null || true
  brew tap hashicorp/tap         2>/dev/null || true

  log "Installing formulae..."
  brew install \
    starship gh jq yq fzf \
    bat eza fd ripgrep zoxide direnv delta \
    zsh-autosuggestions zsh-syntax-highlighting fzf-tab \
    kubernetes-cli kubectx stern k9s helm \
    awscli \
    hashicorp/tap/terraform tflint terraform-docs \
    grafana/grafana/logcli
}

install_macos_extras() {
  log "Installing macOS casks (WezTerm + Nerd Font)..."
  brew install --cask wezterm font-jetbrains-mono-nerd-font || warn "casks may already be installed"
}

link_dotfiles() {
  log "Linking dotfiles into \$HOME..."
  mkdir -p "$HOME/.config/zsh" "$HOME/.config/starship" "$HOME/.claude"
  ln -sfn "$DOTS/zsh/.zshrc"             "$HOME/.zshrc"
  ln -sfn "$DOTS/starship/starship.toml" "$HOME/.config/starship/starship.toml"
  ln -sfn "$DOTS/zsh/aliases.zsh"        "$HOME/.config/zsh/aliases.zsh"
  ln -sfn "$DOTS/zsh/functions.zsh"      "$HOME/.config/zsh/functions.zsh"
  ln -sfn "$DOTS/wezterm/.wezterm.lua"   "$HOME/.wezterm.lua"
  ln -sfn "$DOTS/wezterm/assets"         "$HOME/.wezterm-assets"   # background image(s)
  # Claude Code: global instructions, settings, status line, hooks
  mkdir -p "$HOME/.claude/hooks"
  ln -sfn "$DOTS/claude/CLAUDE.md"                  "$HOME/.claude/CLAUDE.md"
  ln -sfn "$DOTS/claude/settings.json"             "$HOME/.claude/settings.json"
  ln -sfn "$DOTS/claude/statusline.py"             "$HOME/.claude/statusline.py"
  ln -sfn "$DOTS/claude/hooks/suggest-compact.py"  "$HOME/.claude/hooks/suggest-compact.py"
}

install_claude_plugins() {
  command -v claude >/dev/null 2>&1 || { warn "claude CLI not found — skipping plugin install"; return; }
  log "Registering Claude Code plugin marketplaces..."
  claude plugin marketplace add anthropics/claude-plugins-official  2>/dev/null || true
  claude plugin marketplace add forrestchang/andrej-karpathy-skills 2>/dev/null || true
  log "Installing Claude Code plugins..."
  local p
  for p in superpowers claude-code-setup claude-md-management skill-creator frontend-design context7; do
    claude plugin install "$p@claude-plugins-official" 2>/dev/null && log "  ✓ $p" || warn "  ✗ $p (skipped)"
  done
  claude plugin install andrej-karpathy-skills@karpathy-skills 2>/dev/null && log "  ✓ andrej-karpathy-skills" || warn "  ✗ andrej-karpathy-skills (skipped)"
}

install_vscode() {
  command -v code >/dev/null 2>&1 || { warn "VS Code 'code' CLI not found — skipping VS Code setup"; return; }
  local user_dir
  case "$OS" in
    Darwin) user_dir="$HOME/Library/Application Support/Code/User" ;;
    Linux)  user_dir="$HOME/.config/Code/User" ;;
  esac
  log "Linking VS Code settings..."
  mkdir -p "$user_dir"
  ln -sfn "$DOTS/vscode/settings.json" "$user_dir/settings.json"
  if grep -qi microsoft /proc/version 2>/dev/null; then
    warn "WSL2: this symlink only applies to a Linux-native VS Code. If you run VS Code"
    warn "on Windows + Remote-WSL, also copy vscode/settings.json to %APPDATA%\\Code\\User\\"
  fi
  log "Installing VS Code extensions..."
  while IFS= read -r ext; do
    ext="${ext%%#*}"; ext="${ext// /}"          # strip inline comments + spaces
    [[ -z "$ext" ]] && continue
    code --install-extension "$ext" --force >/dev/null 2>&1 && log "  ✓ $ext" || warn "  ✗ $ext (skipped)"
  done < "$DOTS/vscode/extensions.txt"
}



install_gh_dash() {
  command -v gh >/dev/null || return
  if ! gh auth status >/dev/null 2>&1; then
    warn "gh not authed yet — skipping gh-dash. Run: gh auth login && gh extension install dlvhdr/gh-dash"
    return
  fi
  if gh extension list 2>/dev/null | grep -q dlvhdr/gh-dash; then return; fi
  log "Installing gh-dash extension..."
  gh extension install dlvhdr/gh-dash
}

main() {
  case "$OS" in
    Darwin)
      log "macOS detected"
      ensure_brew
      install_brew_packages
      install_macos_extras
      ;;
    Linux)
      if grep -qi microsoft /proc/version 2>/dev/null; then log "WSL2 detected"; else log "Linux detected"; fi
      ensure_brew
      install_brew_packages
      ;;
    *)
      echo "unsupported OS: $OS"; exit 1 ;;
  esac
  link_dotfiles
  install_vscode
  install_gh_dash
  install_claude_plugins
  cat <<EOF

[1mDone.[0m Next steps:
  1. exec zsh
  2. (macOS) set WezTerm font to JetBrainsMono Nerd Font on first launch
  3. (Windows) install WezTerm from https://wezfurlong.org/wezterm/install/windows.html
     - copy ~/dotfiles/wezterm/.wezterm.lua  -> %USERPROFILE%\.wezterm.lua
     - copy ~/dotfiles/wezterm/assets\\       -> %USERPROFILE%\.wezterm-assets\\  (background image)
  4. WezTerm is now the multiplexer: leader is Ctrl-a (see docs/wezterm.md).
EOF
}

main "$@"
