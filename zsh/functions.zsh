# ============================================================================
#   Functions — operational helpers for AWS + EKS + LGTM
# ============================================================================

# --- AWS ---
aslogin() {
  local profile="${1:-$AWS_PROFILE}"
  [[ -z "$profile" ]] && { echo "usage: aslogin <profile>"; return 1; }
  aws sso login --profile "$profile" && export AWS_PROFILE="$profile"
  aws sts get-caller-identity
}

asp() {
  local p
  p=$(aws configure list-profiles | fzf --prompt='aws profile> ') || return
  export AWS_PROFILE="$p"
  aws sts get-caller-identity 2>/dev/null || aws sso login --profile "$p"
}

# --- EKS ---
kc() {
  local cluster="${1:?usage: kc <cluster> [region]}"
  local region="${2:-${AWS_DEFAULT_REGION:-ap-south-2}}"
  aws eks update-kubeconfig --region "$region" --name "$cluster" --alias "$cluster"
}

eksupd() {
  local cluster
  cluster=$(aws eks list-clusters --query 'clusters[]' --output text \
            | tr '\t' '\n' | fzf --prompt='eks cluster> ') || return
  aws eks update-kubeconfig --name "$cluster" --alias "$cluster"
}

# --- Kubernetes ---
kctx() {
  local ctx
  ctx=$(kubectl config get-contexts -o name | fzf --prompt='ctx> ') || return
  kubectl config use-context "$ctx"
}

kshell() {
  local pod shell
  pod=$(kubectl get pods -o name | fzf --prompt='pod> ') || return
  shell=$(kubectl exec "$pod" -- sh -c 'command -v bash || command -v sh' 2>/dev/null | tail -1)
  kubectl exec -it "$pod" -- "${shell:-/bin/sh}"
}

klogs() {
  local target
  target=$(kubectl get deploy,sts,ds,job -o name 2>/dev/null \
           | fzf --prompt='workload> ') || return
  stern "${target##*/}" --tail 200 --since 10m
}

ksetns()   { kubectl config set-context --current --namespace "$1"; }
kresetns() { kubectl config set-context --current --namespace=""; }

# --- Terraform ---
tfpd() { terraform plan -no-color "$@" | delta; }

rm_tf_lock() {
  local TABLE_NAME="$1" STATE_KEY="$2"
  if [[ -z "$TABLE_NAME" || -z "$STATE_KEY" ]]; then
    echo "Usage: rm_tf_lock <dynamodb-table-name> <terraform-state-key>"
    return 1
  fi
  echo "Removing TF state lock for $STATE_KEY from $TABLE_NAME..."
  aws dynamodb delete-item --table-name "$TABLE_NAME" \
    --key "{\"LockID\": {\"S\": \"$STATE_KEY\"}}" --output json
  echo "Lock removed."
}

# --- Observability ---
lq() {
  local query="${1:?usage: lq <logql> [hours]}"
  local hours="${2:-1}"
  logcli query "$query" --since="${hours}h" --limit=500
}

# --- General productivity ---
fe() {
  local f
  f=$(fd --type f --hidden --exclude .git \
       | fzf --preview 'bat -n --color=always {}' --preview-window=right:60%) || return
  ${EDITOR:-nvim} "$f"
}

rgo() {
  local hit
  hit=$(rg --line-number --no-heading --color=always --smart-case "${@:-}" \
        | fzf --ansi --delimiter=: \
              --preview 'bat -n --color=always --highlight-line {2} {1}' \
              --preview-window 'right:60%:+{2}+3') || return
  IFS=: read -r file line _ <<<"$hit"
  ${EDITOR:-nvim} "+${line}" "$file"
}
