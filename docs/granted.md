# granted (`assume`)

AWS credential helper from Common Fate. The binary is named `assume` (not
`granted` — that's the project name). Wraps SSO/IAM role assumption with
better ergonomics: parallel session management, "open this profile in a
browser tab", role chaining.

## Why it matters

Your current setup uses `aws sso login` directly via your `aslogin` function.
That's fine for one profile (`obsrv`). When you onboard more accounts, granted
becomes the cleaner pattern:

- **Browser-isolated console access:** open multiple AWS accounts in
  Firefox containers / Chrome profiles simultaneously.
- **Parallel CLI sessions:** assume different profiles in different shells
  without overwriting each other.
- **Auto-refresh** of expiring SSO sessions in a long-running shell.

For a single-account workflow, your `aslogin` is enough. Adopt granted when
you start juggling 2+ accounts.

## Setup (one-time)

```bash
assume --setup
```

Opens an interactive setup that:
- Configures the browser handler (Firefox + multi-account containers, or
  Chrome with profiles)
- Validates `~/.aws/config` profiles
- Sets up shell completion

## Daily commands

| Command | What |
| ------- | ---- |
| `assume` | Interactive picker → set creds in current shell |
| `assume <profile>` | Set creds for the specified profile |
| `assume -c <profile>` | Open the profile in a browser tab (CLI doesn't change) |
| `assume --console <profile>` | Same as `-c`, full flag |
| `assume -e <profile>` | Export creds as `AWS_*` env vars only (no shell modification) |
| `assume --unset` | Clear current shell's AWS creds |
| `assume -u` | Update granted (self-update) |

## Workflow recipes

### Switch to a profile in the current shell
```bash
assume obsrv
# AWS_PROFILE / credentials set; sts get-caller-identity confirms
```

### Open the AWS console for a different account without touching CLI
```bash
assume -c billing
```
A browser opens to the AWS Console for the `billing` profile in an isolated
container/profile. Your terminal session stays on `obsrv`.

### Run one command without persisting
```bash
assume -e prod-readonly aws s3 ls
```

## Auth flow

When you `assume <profile>` and the SSO session is expired:
- Granted opens your browser to the SSO portal
- You authenticate
- Browser closes, terminal returns with valid creds

For long-running sessions (8h+), granted refreshes silently if you've left
the SSO session valid in your browser.

## Browser containers

If you use Firefox: granted integrates with the Multi-Account Containers
extension to color-code each AWS account. No more "wait, am I in prod?"
moments.

Chrome alternative: granted creates separate Chrome profiles per AWS account.

## Tips
- **`--unset` is good hygiene.** When done with privileged work, clear creds.
- **Combine with `direnv`**: a repo's `.envrc` can run `assume <profile>` so
  `cd`-ing into the repo activates the right account automatically.
- **Don't replace `aslogin` immediately.** Your function is fine for `obsrv`.
  Adopt `assume` once you have 2+ accounts to manage.

## See also
- [direnv.md](direnv.md) — pair with `.envrc` for per-repo profile activation
- AWS docs on SSO: <https://docs.aws.amazon.com/singlesignon/>
