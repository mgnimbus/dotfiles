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
  brew tap common-fate/granted   2>/dev/null || true
  brew tap hashicorp/tap         2>/dev/null || true

  log "Installing formulae..."
  brew install \
    starship gh tmux jq yq fzf \
    bat eza fd ripgrep zoxide direnv delta \
    zsh-autosuggestions zsh-syntax-highlighting fzf-tab \
    kubernetes-cli kubectx stern k9s kubecolor helm \
    awscli granted \
    hashicorp/tap/terraform tflint terraform-docs \
    lazygit \
    grafana/grafana/logcli \
    neovim
}

install_macos_extras() {
  log "Installing macOS casks (WezTerm + Nerd Font)..."
  brew install --cask wezterm font-jetbrains-mono-nerd-font || warn "casks may already be installed"
}

link_dotfiles() {
  log "Linking dotfiles into \$HOME..."
  mkdir -p "$HOME/.config/zsh" "$HOME/.config/starship" "$HOME/.claude" "$HOME/.tmux/plugins"
  ln -sfn "$DOTS/zsh/.zshrc"             "$HOME/.zshrc"
  ln -sfn "$DOTS/starship/starship.toml" "$HOME/.config/starship/starship.toml"
  ln -sfn "$DOTS/zsh/aliases.zsh"        "$HOME/.config/zsh/aliases.zsh"
  ln -sfn "$DOTS/zsh/functions.zsh"      "$HOME/.config/zsh/functions.zsh"
  ln -sfn "$DOTS/tmux/.tmux.conf"        "$HOME/.tmux.conf"
  ln -sfn "$DOTS/wezterm/.wezterm.lua"   "$HOME/.wezterm.lua"
  ln -sfn "$DOTS/claude/CLAUDE.md"       "$HOME/.claude/CLAUDE.md"
}

install_tpm() {
  [[ -d "$HOME/.tmux/plugins/tpm" ]] && return
  log "Cloning tmux plugin manager..."
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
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
  install_tpm
  install_gh_dash
  cat <<EOF

[1mDone.[0m Next steps:
  1. exec zsh
  2. tmux, then press Ctrl-a Shift-i  (installs tmux plugins)
  3. (macOS) set WezTerm font to JetBrainsMono Nerd Font on first launch
  4. (Windows) install WezTerm from https://wezfurlong.org/wezterm/install/windows.html
     and copy ~/dotfiles/wezterm/.wezterm.lua to %USERPROFILE%\.wezterm.lua
EOF
}

main "$@"
