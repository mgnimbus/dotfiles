# tflint + terraform-docs

Two helpers around `terraform` itself. They don't change how you run plan/apply
— they augment authoring quality.

## tflint

Linter for Terraform code. Catches errors before plan: invalid arguments,
unused variables, AWS-specific best practices.

### Daily usage

```bash
tflint                    # lint current dir
tflint --recursive        # lint all subdirs
tflint --format=compact   # one issue per line (good for pre-commit hooks)
tflint --init             # one-time: install plugins (eg. AWS plugin)
```

### One-time per repo

Initialize plugins (AWS rules, GCP rules, etc.):

```bash
cd terraform/
tflint --init
```

This downloads plugin binaries based on a `.tflint.hcl`:

```hcl
# terraform/.tflint.hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.30.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}
```

### Workflow recipes

**Pre-plan smoke check:**
```bash
tff && tfv && tflint && tfp     # fmt → validate → lint → plan
```

**CI integration:**
```bash
tflint --format=compact --recursive --force
```

### What tflint catches that `terraform validate` doesn't
- Deprecated AWS arguments (e.g. `aws_instance.tenancy = "default"` is
  deprecated)
- Invalid AMI IDs / instance types for your region
- Required tags missing
- Variable type mismatches at use sites
- `count` on resources that should be `for_each`

---

## terraform-docs

Generates Markdown docs from your modules — variables, outputs, resources,
required providers — straight from the HCL.

### Daily usage

```bash
terraform-docs markdown table .       # write a Markdown table to stdout
terraform-docs markdown table . > README.md
terraform-docs markdown . --output-file README.md --output-mode inject
```

### Recommended config (`.terraform-docs.yml` in module root)

```yaml
formatter: markdown table

sections:
  hide: []
  show: [requirements, providers, modules, resources, inputs, outputs]

content: |-
  {{ .Header }}
  ## Usage
  See `examples/`.
  {{ .Requirements }}
  {{ .Providers }}
  {{ .Modules }}
  {{ .Resources }}
  {{ .Inputs }}
  {{ .Outputs }}

output:
  file: README.md
  mode: inject
  template: |-
    <!-- BEGIN_TF_DOCS -->
    {{ .Content }}
    <!-- END_TF_DOCS -->
```

Now `terraform-docs .` updates the README between the BEGIN/END markers,
keeping prose intact.

### Workflow recipe

For each module:
```bash
cd terraform/modules/eks
terraform-docs .          # writes/updates README.md
```

Add a pre-commit hook to enforce:
```yaml
# .pre-commit-config.yaml
- repo: https://github.com/terraform-docs/terraform-docs
  rev: v0.18.0
  hooks:
    - id: terraform-docs-go
      args: [--config=.terraform-docs.yml, markdown, table, .]
```

## Tips
- **Don't lint generated `.terraform/` dirs.** tflint already skips them.
- **terraform-docs is non-destructive when using `inject` mode** — it only
  rewrites between the markers, so prose around the generated content survives.
- **Pair tflint + tfsec / trivy** for security scanning. tflint is correctness;
  tfsec/trivy is security posture. Adopt as needed.

## See also
- `tfpd` — your wrapper for `terraform plan | delta`, makes plans readable
- [delta.md](delta.md) — diff highlighter for `tfpd`
