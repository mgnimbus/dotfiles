#!/usr/bin/env python3
"""
Claude Code status line: model · effort · context% · cost · git branch.

Reads session JSON on stdin (see code.claude.com/docs/en/statusline).
Effort isn't in that feed, so it's read from ~/.claude/settings.json
(`effortLevel` — the configured value, not a live /effort override).
Dependency-free; any failure degrades gracefully to a minimal line.
"""
import json
import os
import subprocess
import sys

# ANSI colors
DIM, CYAN, AMBER, GREEN, RED, RESET = "\033[2m", "\033[36m", "\033[33m", "\033[32m", "\033[31m", "\033[0m"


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


def bar(pct, width=10):
    filled = max(0, min(width, round(pct / 100 * width)))
    return "▓" * filled + "░" * (width - filled)


def main():
    try:
        data = json.loads(sys.stdin.read() or "{}")
    except Exception:
        data = {}

    model = (data.get("model") or {}).get("display_name", "?")
    ctx = data.get("context_window") or {}
    pct = ctx.get("used_percentage")
    pct = int(pct) if isinstance(pct, (int, float)) else 0
    cost = (data.get("cost") or {}).get("total_cost_usd")
    cwd = (data.get("workspace") or {}).get("current_dir") or os.getcwd()
    effort = read_effort()

    # Color the context meter by pressure (green→amber→red).
    ctx_color = GREEN if pct < 60 else (AMBER if pct < 85 else RED)
    parts = [
        f"{CYAN}{model}{RESET}",
        f"{DIM}⚡{effort}{RESET}",
        f"{ctx_color}{bar(pct)} {pct}%{RESET}",
    ]
    if isinstance(cost, (int, float)):
        parts.append(f"{DIM}${cost:.3f}{RESET}")
    branch = git_branch(cwd)
    if branch:
        parts.append(f"{DIM} {branch}{RESET}")

    sys.stdout.write(f"{DIM}·{RESET} ".join(parts))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        sys.stdout.write("claude")
    sys.exit(0)
