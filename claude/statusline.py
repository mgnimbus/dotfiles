#!/usr/bin/env python3
"""
Claude Code status line, Starship-inspired.

Mirrors your Starship format with Catppuccin Mocha palette:
  LEFT:  directory · model · effort · context%
  RIGHT: workspace-info (repo/branch/status) · cmd metrics

Reads session JSON on stdin; effort from ~/.claude/settings.json.
Dependency-free; graceful degradation on any failure.
"""
import json
import os
import subprocess
import sys

# Catppuccin Mocha palette (ANSI 24-bit)
class Col:
    RESET      = "\033[0m"
    # Attributes
    DIM        = "\033[2m"
    BOLD       = "\033[1m"
    # Colors (dimmed to match Claude's status line rendering)
    SAPPHIRE   = "\033[38;2;116;199;236m"    # Directory (bold sapphire)
    MAUVE      = "\033[38;2;203;166;247m"    # Git branch
    YELLOW     = "\033[38;2;249;226;175m"    # Git status
    TEAL       = "\033[38;2;148;226;213m"    # Kubernetes
    BLUE       = "\033[38;2;137;180;250m"    # AWS (bold blue)
    LAVENDER   = "\033[38;2;180;190;254m"    # Terraform (bold lavender)
    GREEN      = "\033[38;2;166;227;161m"    # Success char
    RED        = "\033[38;2;243;139;168m"    # Error char
    TEXT       = "\033[38;2;205;214;244m"    # Default text


def read_effort():
    try:
        with open(os.path.expanduser("~/.claude/settings.json")) as fh:
            return json.load(fh).get("effortLevel", "?")
    except Exception:
        return "?"


def git_branch(cwd):
    try:
        out = subprocess.run(
            ["git", "-C", cwd, "rev-parse", "--abbrev-ref", "HEAD"],
            capture_output=True, text=True, timeout=1,
        )
        b = out.stdout.strip()
        return b if out.returncode == 0 and b else None
    except Exception:
        return None


def git_status(cwd):
    """Return git status if dirty, else None."""
    try:
        out = subprocess.run(
            ["git", "-C", cwd, "status", "--porcelain"],
            capture_output=True, text=True, timeout=1,
        )
        if out.returncode == 0 and out.stdout.strip():
            return "✱"
        return None
    except Exception:
        return None


def shorten_cwd(cwd):
    """Mimic Starship's truncation_length=3, truncate_to_repo=true."""
    home = os.path.expanduser("~")
    if cwd == home:
        return "~"
    if cwd.startswith(home + "/"):
        rel = cwd[len(home) + 1:]
    else:
        rel = cwd

    # Truncate to last 3 segments
    parts = rel.split("/")
    if len(parts) > 3:
        parts = ["…"] + parts[-3:]
    return "/".join(parts)


def context_bar(pct, width=10):
    """Visual progress bar."""
    if pct is None:
        return None
    filled = max(0, min(width, round(pct / 100 * width)))
    return "▓" * filled + "░" * (width - filled)


def main():
    try:
        data = json.loads(sys.stdin.read() or "{}")
    except Exception:
        data = {}

    # Extract session info
    model = (data.get("model") or {}).get("display_name", "?")
    cwd = (data.get("workspace") or {}).get("current_dir") or os.getcwd()
    repo = (data.get("workspace") or {}).get("repo")
    effort = read_effort()
    ctx = data.get("context_window") or {}
    used_pct = ctx.get("used_percentage")
    if isinstance(used_pct, (int, float)):
        used_pct = int(used_pct)
    else:
        used_pct = None

    # LEFT SIDE segments
    left_parts = []

    # Directory
    dir_display = shorten_cwd(cwd)
    left_parts.append(f"{Col.SAPPHIRE}{dir_display}{Col.RESET}")

    # Model
    left_parts.append(f"{Col.TEXT}{model}{Col.RESET}")

    # Effort (dim)
    left_parts.append(f"{Col.DIM}⚡{effort}{Col.RESET}")

    # Context usage (colored by pressure)
    if used_pct is not None:
        bar = context_bar(used_pct)
        if used_pct < 60:
            ctx_color = Col.GREEN
        elif used_pct < 85:
            ctx_color = Col.YELLOW
        else:
            ctx_color = Col.RED
        left_parts.append(f"{ctx_color}{bar} {used_pct}%{Col.RESET}")

    # RIGHT SIDE segments (sparse, right-aligned feel)
    right_parts = []

    # Git branch + status
    branch = git_branch(cwd)
    if branch:
        branch_str = f"{Col.MAUVE} {branch}{Col.RESET}"
        status = git_status(cwd)
        if status:
            branch_str += f" {Col.YELLOW}{status}{Col.RESET}"
        right_parts.append(branch_str)

    # Kubernetes context (if present in data)
    k8s = data.get("kubernetes")
    if k8s:
        k8s_ctx = k8s.get("context", "?")
        ns = k8s.get("namespace")
        ns_str = f" ({ns})" if ns else ""
        right_parts.append(f"{Col.TEAL}☸ {k8s_ctx}{ns_str}{Col.RESET}")

    # AWS profile (if present in data)
    aws = data.get("aws")
    if aws:
        profile = aws.get("profile", "?")
        right_parts.append(f"{Col.DIM}{Col.BLUE}󰅟 {profile}{Col.RESET}")

    # Terraform workspace (if present in data)
    tf = data.get("terraform")
    if tf:
        ws = tf.get("workspace", "?")
        right_parts.append(f"{Col.LAVENDER}󱁢 {ws}{Col.RESET}")

    # Command duration (if present and significant)
    cmd_dur = data.get("cmd_duration")
    if isinstance(cmd_dur, (int, float)) and cmd_dur >= 1500:
        if cmd_dur < 1000000:  # < ~16 min
            dur_str = f"{cmd_dur / 1000:.1f}s"
        else:
            dur_str = f"{cmd_dur / 60000:.1f}m"
        right_parts.append(f"{Col.DIM}in {Col.YELLOW}{dur_str}{Col.RESET}")

    # Render
    left = f"{Col.DIM}·{Col.RESET} ".join(left_parts)
    right = f" {Col.DIM}·{Col.RESET} ".join(right_parts) if right_parts else ""

    output = left
    if right:
        output += f"  {Col.DIM}·{Col.RESET}  {right}"

    sys.stdout.write(output)


if __name__ == "__main__":
    try:
        main()
    except Exception:
        sys.stdout.write(f"{Col.TEXT}claude{Col.RESET}")
    sys.exit(0)
