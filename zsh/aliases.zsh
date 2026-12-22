# ============================================================================
#   Aliases — operational efficiency for AWS + EKS + LGTM
# ============================================================================

# --- general ---
alias c='clear'
alias reload='exec zsh'

# The '=' forces word-splitting, ensuring 'code' and '--wait' are parsed correctly
alias edit-zsh='${=VISUAL:-code --wait} ~/.zshrc'
alias edit-aliases='${=VISUAL:-code --wait} ~/.config/zsh/aliases.zsh'
alias edit-fns='${=VISUAL:-code --wait} ~/.config/zsh/functions.zsh'
alias edit-star='${=VISUAL:-code --wait} ~/.config/starship/starship.toml'
alias edit-kube='${=VISUAL:-code --wait} ~/.kube/config'
alias aws-creds='${=VISUAL:-code --wait} ~/.aws/credentials'
alias aws-conf='${=VISUAL:-code --wait} ~/.aws/config'

# --- ls / cat ---
alias ls='eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions'
alias ll='eza -la --git --group-directories-first --icons=always'
alias lt='eza --tree --level=2 --icons=always'
alias cat='bat --paging=never'

# --- git ---
alias g='git'
alias gs='git status -sb'
alias gc='git clone'
alias gch='git checkout'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias gcam='git commit -a -m'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsync='git pull --rebase origin main'
# --- gh ---
alias ghd='gh dash'
alias ghpr='gh pr create --fill --web'
alias ghrl='gh run list --limit 10'
alias ghrw='gh run watch'
alias ghrv='gh run view --log'

# --- kubernetes (lean) ---
alias k='kubectl'
alias kx='kubectx'
alias kn='kubens'
alias k9='k9s'

alias ks='kubectl get ns'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deploy'
alias kgi='kubectl get ingress'
alias kgn='kubectl get nodes'
alias kgns='kubectl get namespaces'
alias kga='kubectl get all'
alias kgpa='kubectl get pods -A'
alias kdp='kubectl describe pod'
alias kev='kubectl get events --sort-by=.lastTimestamp'
alias ktop='kubectl top pod --containers'
alias ktopn='kubectl top node'
alias kex='kubectl exec -it'
alias klf='stern --tail 100'
alias pnr='kubectl get pods -A --field-selector=status.phase!=Running'
alias kdebug='kubectl run -it --rm debug --image=nicolaka/netshoot -- sh'

# --- helm ---
alias hl='helm list'
alias hi='helm install'
alias hu='helm upgrade'


# Namespace shortcuts: switch once, run k* commands.
alias mim='kubens mimir'
alias lok='kubens loki'
alias tmp='kubens tempo'
alias graf='kubens grafana'
alias otel='kubens opentelemetry-collector'
alias mm='kubens meta-monitoring'
alias ngx='kubens nginx-ingress'

# --- aws ---
alias awsid='aws sts get-caller-identity'
alias awsls='aws configure list-profiles'
alias awswho='echo "profile=$AWS_PROFILE region=$AWS_DEFAULT_REGION"'
alias obsrv='export AWS_PROFILE=obsrv'

# --- terraform ---
alias tf='terraform'
alias ti='terraform init'
alias tp='terraform plan -out=.tfplan'
alias ta='terraform apply .tfplan'
alias taa='terraform apply -auto-approve'
alias td='terraform destroy'
alias tdd='terraform destroy -auto-approve'
alias to='terraform output'
alias tff='terraform fmt -recursive'
alias tfv='terraform validate'
alias tfw='terraform workspace'
alias rt='rm -rf .terraform/ .terraform.lock.hcl'
alias tfi='terraform init -upgrade'
alias tfl='terraform plan -lock=false'
# --- observability (LGTM) ---
alias logq='logcli query'
alias logl='logcli labels'
alias kpf-otel='kubectl port-forward svc/otel-collector 55679:55679'
alias kpf-graf='kubectl port-forward svc/grafana 3000:80'
