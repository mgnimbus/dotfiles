# Advisor mode

An executor model consults a stronger advisor model partway through a task. Use
this file for two things:

- **(A) Working on a prompt in a session that has an advisor.** The skill's own
  workflow (SKILL.md, "Advisor mode") covers this.
- **(B) Designing a prompt for a deployment that should use one.** The API setup
  and executor prompt blocks are below.

Sources (verified 2026-12-14):
- https://platform.claude.com/docs/en/agents-and-tools/tool-use/advisor-tool
- https://platform.claude.com/docs/en/models/sonnet-5-5/whats-new-sonnet-5-5 (pairings)

## Where it exists

- **Claude Code:** `/advisor <model>` turns it on for the session, and `/advisor`
  changes or disables it. The main model then has an `advisor` tool that takes no
  parameters and forwards the whole transcript.
- **Messages API (beta, header `advisor-tool-2026-03-01`):** add this to `tools`:

```json
{"type": "advisor_20260301", "name": "advisor", "model": "claude-opus-5-5", "max_uses": 3, "max_tokens": 2048}
```

  `model` is required. `max_uses` is per turn and unlimited by default. `max_tokens`
  caps the advisor's output per call (minimum 1024), and the top-level `max_tokens`
  does not bound it. `caching: {"type": "ephemeral", "ttl": "5m"}` is worth turning
  on only when you expect 3 or more calls.
- **Managed Agents:** set `advisor` in the agent's `multiagent` block.

## When to propose it (B)

Propose it when the user runs long-horizon agentic work (coding agents, computer
use, multistep research) on a cheaper executor and wants more quality:

- Sonnet on complex tasks → add an Opus advisor (similar or lower total cost) or a
  Fable 5.2 advisor (the largest quality gain).
- Haiku and wants a step up → Opus or Fable advisor. That costs more than Haiku
  alone but less than switching the executor.
- Coding: a Sonnet executor at `medium` effort with an Opus advisor gets close to
  Sonnet at default effort, for less.

Don't propose it for single-turn Q&A, for model pickers where users already
choose cost vs. quality, or where every turn needs the strongest model anyway.

## Valid pairings

The advisor must be Sonnet 4.6 or better and at least as capable as the executor.

| Executor | Allowed advisors |
| --- | --- |
| Opus 5.5 | Fable 5.x; Opus 5.5; Opus 5 |
| Sonnet 5.5 | Fable 5.x; Opus 5.5; Opus 5; Sonnet 5.5. Advice comes back **encrypted** (`advisor_redacted_result`), so your client can't read it |
| Haiku 5.5 | Fable 5.x; Opus 5.5, 5, 4.8, 4.7; Sonnet 5.5, 5; Haiku 5.5 |
| Fable 5.2 | Fable 5.2 only (anything else → 400). Advice comes back encrypted |

## Executor prompt blocks (B)

The tool's built-in description already asks for early calls. For research tasks,
no extra prompt is needed. On coding tasks executors tend to under-call. To get
about 2 or 3 calls per task, **prepend** these two blocks to the executor system
prompt, before any other sentence that mentions the advisor.

Timing:

```text
You have access to an `advisor` tool backed by a stronger reviewer model. It takes NO parameters — when you call advisor(), your entire conversation history is automatically forwarded. They see the task, every tool call you've made, every result you've seen.

Call advisor BEFORE substantive work — before writing, before committing to an interpretation, before building on an assumption. If the task requires orientation first (finding files, fetching a source, seeing what's there), do that, then call advisor. Orientation is not substantive work. Writing, editing, and declaring an answer are.

Also call advisor:
- When you believe the task is complete. BEFORE this call, make your deliverable durable: write the file, save the result, commit the change. The advisor call takes time; if the session ends during it, a durable result persists and an unwritten one doesn't.
- When stuck — errors recurring, approach not converging, results that don't fit.
- When considering a change of approach.

On tasks longer than a few steps, call advisor at least once before committing to an approach and once before declaring done. On short reactive tasks where the next action is dictated by tool output you just read, you don't need to keep calling — the advisor adds most of its value on the first call, before the approach crystallizes.
```

Treating the advice (put this directly after the timing block):

```text
Give the advice serious weight. If you follow a step and it fails empirically, or you have primary-source evidence that contradicts a specific claim (the file says X, the paper states Y), adapt. A passing self-test is not evidence the advice is wrong — it's evidence your test doesn't check what the advice is checking.

If you've already retrieved data pointing one way and the advisor points another: don't silently switch. Surface the conflict in one more advisor call — "I found X, you suggest Y, which constraint breaks the tie?" The advisor saw your evidence but may have underweighted it; a reconcile call is cheaper than committing to the wrong branch.
```

If the agent has a planner tool (a to-do list, say), add one sentence telling it
to call the advisor before that tool, so the advisor's plan feeds into it.

### Model-specific adjustments

- **Haiku executor, mostly coding:** the docs give a longer alternative block with
  a "hard rule" (advisor call before the first write). It was measured on Haiku 4.5
  and cost about 4 points on lookup-heavy workloads. Copy it from the source page
  only for coding-dominant traffic.
- **Haiku executor that never calls it:** before the 2nd assistant turn, append a
  user message such as "You have not consulted the advisor yet. If the task has a
  non-obvious design decision or a failure mode you haven't ruled out, call advisor
  now before committing to an approach." This was measured on Haiku 4.5 (+7
  points). It had no effect on Sonnet. **Never use it on Opus**, where it lowered
  pass rates slightly.
- **Opus executor:** it usually calls the advisor at a good rate without help.
  Only if you have seen it skip consults that would have helped, add:

```text
Call advisor for design, architecture, and risk questions where you won't touch a file. If your response would be analysis or a recommendation with no other tool calls, call advisor first. That judgment call is exactly where a second opinion is highest-value. (This does not apply to simple factual lookups or arithmetic; those you answer directly.)

Hard rule: your first write_file, edit_file, or state-changing bash call on a task must be preceded by an advisor call in the same or an earlier turn. Read-only orientation commands (ls, cat, grep, find) are not state-changing. This is a checkpoint, not a difficulty judgment. It applies to one-line edits too.
```

  It is not a default: on a mixed workload the net effect was flat because Opus
  then over-called.

### Cost

Advisor output is the largest cost. The advisor reads the user message as
context, so a line addressed to it there works best:

```text
(Advisor: please keep your guidance under 80 words. I need a focused starting point, not a comprehensive plan.)
```

The limit is soft, so ask for about 80% of the real ceiling. Use the tool's
`max_tokens` for a hard cap. For a per-conversation budget, count calls on the
client and remove the tool from `tools` at the cap. If you send thinking blocks
back, set `prefix_mismatch_behavior: "drop_block"` first.

## Verify

- Check the transcript for an advisor call after orientation and before the first
  edit, plus one before "done", on 3 coding tasks.
- Compare pass rate and total cost with and without the advisor on the same tasks.
  The gain shrinks as the executor gets closer to the advisor's capability.
