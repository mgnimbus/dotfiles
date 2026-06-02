# Personal conventions

I am a senior platform / observability engineer working with:
AWS, EKS, Terraform, OpenTelemetry, and the Grafana LGTM stack (Loki/Grafana/Tempo/Mimir).

## Defaults
- Assume zsh + WezTerm. WezTerm is the multiplexer (leader = Ctrl-a); no tmux. Don't suggest editor-bound workflows.
- Prefer terminal-native solutions over GUIs.
- I run Claude Code in a WezTerm pane.
- Be terse. No restating my question. No closing summaries unless asked.

## Code
- Terraform: HCL formatted, no Terragrunt.
- Kubernetes manifests: plain YAML or Helm. No Kustomize unless I introduce it.
- Shell: zsh-compatible, scripts use `set -euo pipefail`.

## Operational guardrails
- NEVER run `terraform apply`, `terraform destroy`, or `kubectl delete` without
  explicit confirmation in this session.
- For EKS: never modify aws-auth, CNI config, or node group scaling without confirmation.
- For LGTM: never touch retention or ingestion limits without confirmation.

## Style
- Use the right language tag on fenced code blocks.
- For kubectl, always pass `-n <namespace>` explicitly — don't rely on default context.
- For AWS, always show me the profile/region you're operating against.
