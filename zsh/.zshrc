# ============================================================================
#   Zsh — cross-platform (WSL2 + macOS), brew-managed plugins
# ============================================================================

# --- Homebrew (macOS arm64 + Linuxbrew) ---
# Resolve the prefix once and reuse it everywhere (no runtime `brew --prefix`).
if   [[ -x /opt/homebrew/bin/brew              ]]; then BREW_PREFIX=/opt/homebrew
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then BREW_PREFIX=/home/linuxbrew/.linuxbrew
fi
[[ -n $BREW_PREFIX ]] && eval "$("$BREW_PREFIX/bin/brew" shellenv)"

# --- PATH ---
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" "$HOME/.krew/bin" $path)
export PATH

# --- Defaults ---
export EDITOR='code --wait'
export VISUAL='code --wait'
export PAGER='less -R'
export LESS='-R --mouse'
export AWS_PROFILE='obsrv'
export AWS_DEFAULT_REGION='ap-south-2'
export BAT_THEME='Catppuccin Mocha'
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

# --- History ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
HISTDUP=erase
setopt APPEND_HISTORY SHARE_HISTORY INC_APPEND_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_SPACE HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS \
       HIST_IGNORE_DUPS HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS

# --- Shell options ---
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS NO_BEEP

# --- Completion ---
autoload -Uz compinit
if [[ -f "${HOME}/.cache/zcompdump-${ZSH_VERSION}" ]]; then
  compinit -C -d "${HOME}/.cache/zcompdump-${ZSH_VERSION}"
else
  compinit -d "${HOME}/.cache/zcompdump-${ZSH_VERSION}"
fi
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- Plugins (brew-managed; portable across Linuxbrew + macOS) ---
# $BREW_PREFIX is already resolved above — no extra subprocess here.
[[ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -f "$BREW_PREFIX/share/fzf-tab/fzf-tab.zsh" ]] && \
  source "$BREW_PREFIX/share/fzf-tab/fzf-tab.zsh"
# syntax-highlighting MUST be sourced last
[[ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# fzf-tab previews
zstyle ':fzf-tab:complete:*:*' fzf-preview \
  'eza -1 --color=always $realpath 2>/dev/null || bat -n --color=always $realpath 2>/dev/null'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:kubectl_*:*' fzf-preview \
  'kubectl describe ${words[2]} $word 2>/dev/null'

# --- Tool inits ---
eval "$(starship init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
eval "$(fzf --zsh)"

# --- FZF (Catppuccin Mocha) + fd ---
fg="#cdd6f4"; bg="#1e1e2e"; bg_hl="#313244"
purple="#cba6f7"; blue="#89b4fa"; cyan="#94e2d5"
export FZF_DEFAULT_OPTS="--height 60% --layout=reverse --border --bind ctrl-/:toggle-preview \
--color=fg:${fg},bg:${bg},hl:${purple},fg+:${fg},bg+:${bg_hl},hl+:${purple},\
info:${blue},prompt:${cyan},pointer:${cyan},marker:${cyan},spinner:${cyan},header:${cyan}"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --strip-cwd-prefix --exclude .git'

_preview='if [ -d {} ]; then eza --tree --color=always {} | head -200; \
else bat -n --color=always --line-range :500 {}; fi'
export FZF_CTRL_T_OPTS="--preview '$_preview'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

_fzf_compgen_path() { fd --hidden --exclude .git . "$1"; }
_fzf_compgen_dir()  { fd --type=d --hidden --exclude .git . "$1"; }

# --- Keybindings ---
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
bindkey '^R'   fzf-history-widget

# --- Aliases & functions ---
[[ -f "$HOME/.config/zsh/aliases.zsh"   ]] && source "$HOME/.config/zsh/aliases.zsh"
[[ -f "$HOME/.config/zsh/functions.zsh" ]] && source "$HOME/.config/zsh/functions.zsh"

# --- WSL2 clipboard bridge ---
if grep -qi microsoft /proc/version 2>/dev/null; then
  alias pbcopy='/mnt/c/Windows/System32/clip.exe'
  alias pbpaste='powershell.exe -NoProfile Get-Clipboard | tr -d "\r"'
fi

# --- zoxide (must be last so no later alias can shadow `cd`) ---
export _ZO_DOCTOR=0
eval "$(zoxide init zsh --cmd cd)"

# --- Local overrides (machine-specific, not committed) ---
# Put machine-specific PATH/secrets/aliases here (e.g. the Antigravity CLI export).
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Grafana MCP credentials (dev)
[ -f ~/.config/observability/grafana-mcp.env ] && source ~/.config/observability/grafana-mcp.env
