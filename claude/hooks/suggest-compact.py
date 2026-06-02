#!/usr/bin/env python3
"""
Strategic-compact nudge — a Claude Code PreToolUse hook.

Counts file-mutation tool calls (Edit/Write) per session and, once the count
crosses a threshold, injects a one-line reminder suggesting /compact at the
next logical breakpoint. Adapted from affaan-m/ECC's suggest-compact.js.

Design rules:
  - Never block a tool. Any error → exit 0 silently.
  - No third-party deps (stdlib json only).
  - Counter is per-session, stored under ~/.claude/.compact-counter/.

Tune with env vars:
  COMPACT_THRESHOLD  first nudge at this many edits   (default 35)
  COMPACT_INTERVAL   repeat nudge every N edits after  (default 25)
"""
import json
import os
import re
import sys

THRESHOLD = max(1, min(10_000, int(os.environ.get("COMPACT_THRESHOLD", "35") or "35")))
INTERVAL = max(1, min(10_000, int(os.environ.get("COMPACT_INTERVAL", "25") or "25")))
COUNTER_DIR = os.path.expanduser("~/.claude/.compact-counter")


def emit(count: int, message: str) -> None:
    """Surface a nudge to the model via the documented PreToolUse channel."""
    out = {
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "additionalContext": f"[strategic-compact] {count} edits this session — {message}",
        }
    }
    sys.stdout.write(json.dumps(out))


def main() -> None:
    # Read the hook payload; tolerate empty/invalid stdin.
    session_id = "default"
    try:
        raw = sys.stdin.read()
        if raw.strip():
            data = json.loads(raw)
            session_id = data.get("session_id") or os.environ.get("CLAUDE_SESSION_ID") or "default"
        else:
            session_id = os.environ.get("CLAUDE_SESSION_ID") or "default"
    except Exception:
        session_id = os.environ.get("CLAUDE_SESSION_ID") or "default"

    session_id = re.sub(r"[^A-Za-z0-9_-]", "_", str(session_id))[:128] or "default"
    path = os.path.join(COUNTER_DIR, f"tool-count-{session_id}")

    # Increment the persisted counter (clamped against corruption).
    count = 0
    try:
        with open(path, "r") as fh:
            count = int(fh.read().strip() or "0")
    except Exception:
        count = 0
    count = max(0, min(1_000_000, count)) + 1

    try:
        os.makedirs(COUNTER_DIR, exist_ok=True)
        with open(path, "w") as fh:
            fh.write(str(count))
    except Exception:
        pass  # counting is best-effort; never fail the tool call

    # Nudge exactly at the threshold, then every INTERVAL edits after it.
    if count == THRESHOLD:
        emit(count, "consider /compact at the next logical breakpoint (after this milestone, before a focus shift).")
    elif count > THRESHOLD and (count - THRESHOLD) % INTERVAL == 0:
        emit(count, "still growing — /compact will drop read file contents & stale reasoning while keeping CLAUDE.md, todos, memory, and git state.")


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass  # absolute backstop: a broken hook must never block work
    sys.exit(0)
