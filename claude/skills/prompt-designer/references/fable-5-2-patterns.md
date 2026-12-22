# Claude Fable 5.2 prompting patterns

Condensed from Anthropic's "Prompting Claude Fable 5.2" guide and the "What's new
in Claude Fable 5.2" page (both read 2026-12-14). Organized by symptom. Each
section gives the symptom, the cause, where the fix goes, and the snippet.
Snippets are meant to be copied as written unless the section says to adapt them.

General rule: make prompt and system changes in new conversations only. A changed
`system`, `tools` or earlier message fails the prefix check with a 400. To change
instructions mid-conversation, put them in the newest turn, or append a
mid-conversation system message where supported.

Add fixes one at a time, for behaviors the user has actually seen, and measure
each one's effect and token cost. Several of them raise output tokens noticeably.

## Contents

1. Effort level selection
2. Turn ends before the work is done
3. Approval requests and approval rules
4. Duplicates code or extends structure instead of improving it
5. Long tool-call runs look silent
6. Too many subagents
7. Caution piles up (needless approvals, routine work held back)
8. Final reports hard to follow
9. `stop_reason: "refusal"` on benign work
10. Where to start on a migration

---

## 1. Effort level selection

Not a prompt fix, but decide it first because it changes which blocks matter.

Default is `high`. At `high` and above the model thinks before almost every reply,
greetings included.

| Effort | Use for |
| --- | --- |
| `low` | quick back-and-forth, well-specified tasks, high-volume or subagent work |
| `medium` | interactive coding, chat, everyday knowledge work |
| `high` | hard coding, research, agentic work, long unattended runs. Most of the capability gain is here |
| `xhigh` | hardest long-running work, only where a gain is measured. Many more tokens |
| `max` | measuring the ceiling; open-ended science and math |

- Rerun the effort sweep. Don't carry over settings from other models: thinking
  per level differs. On coding evals, `low` scores close to what earlier Fable
  versions reached at higher effort.
- "Answer directly without deliberating" does **not** stop thinking at `medium`
  and above. Lower effort instead.
- Effort barely changes response length. Use prompt text for length.
- To mix levels in one conversation and keep the cache: per-message effort (beta,
  header `mid-conversation-output-config-2026-07-01`).
- Agentic work at `low` or `medium`: add the "Finishing work" block (section 2).

## 2. Turn ends before the work is done

Symptom: the turn ends by listing remaining work, offering to continue, or stopping
at an ordinary obstacle (error, timeout, empty result). More common at `low` and
`medium`.

Fix (system prompt):

```text
# Finishing work
Please avoid stopping while you still owe work the user asked for. Be persistent and do not stop unless needed.

While status notes are welcome, as is clarifying with the user on open decisions, carry on with work that does not depend on the user's answer without unnecessary stops.

If you notice yourself inviting the user to redirect you or offering to wait, instead proceed on the next part of the task. You may meet ordinary obstacles like errors, timeouts, locked files, empty results or failing tools. Diagnose them first, and when they are not real blockers, work through them with the access you have (wait and retry, fix the request, use another tool or source) rather than stopping unnecessarily.

If someone clearly decided something is a hard blocker, such as a file marked not to be touched, access that was intentionally withheld, or a safety guardrail, leave it alone, say plainly what you found, and look for another safe way to finish the task. Stopping before the task is complete is very rarely merited, as in when the task can't move forward without user input, or where the blocker is deliberate and should not be worked past. This does not override the need for confirmation on risky or destructive actions.
```

Measured: about half as many sessions ended with unfinished work; output tokens
rose about 30%. Tell the user to keep their own confirmation step for risky or
irreversible actions.

## 3. Approval requests and approval rules

- When resuming after an approval, the user (or harness) should say exactly what
  is approved, e.g. "Yes, run the migration on the staging database", not
  "continue".
- Approval rules in a prompt should name the actions to check. Broad categories
  over-trigger: listing "sending messages to people outside this conversation"
  made the model hold back about half of routine colleague messages.

## 4. Duplicates code or extends structure instead of improving it

Symptom: the model adds to existing structure or duplicates code instead of
consolidating, and reports nearby problems rather than fixing them. Stronger when
the codebase looks like someone else's.

Cause: 5.2 responds closely to what the prompt says about who owns the code.

Fix, only when the user wants it to improve structure as it works:

```text
You are the owner and long-term maintainer of this codebase, and its design is up to you.
```

Measured: consolidating duplicated code went from under 10% of runs to about 75%.
Costs: output tokens up about 70–80%, unrequested changes (often tests and docs),
occasional changes to existing behavior. Tell the user to review the diff, since
PR summaries can omit small changes.

Placement: leave it out where the user owns the code and wants minimal changes.
A scope rule such as "No drive-by refactors, renames or cleanups" does **not**
cancel it, so don't ship both and expect the scope rule to win. This sentence
pulls against `coding-guidelines.md` ("surgical changes"); pick one.

## 5. Long tool-call runs look silent

Symptom: long runs of tool calls with no visible text; the first tool call has no
preamble.

Cause: between-tool progress updates arrive as `thinking` blocks. Under the
default `thinking.display: "omitted"` their text is empty, so clients that render
only `text` look silent.

Fixes, in order:

1. Client: set `display: "updates"` (beta, header
   `thinking-display-updates-2026-08-18`) for short summaries, or `"summarized"`
   for updates plus summarized reasoning. Render non-empty `thinking` blocks
   between tool calls.
2. Harness: count consecutive tool steps with no visible text or non-empty
   thinking. After a run of them, append this after the latest tool results as a
   turn-scoped system message (`clear_at: "next_user_message"`, beta header
   `mid-conversation-system-clear-at-2026-08-21`):

```text
The user hasn't heard from you in a while: say in a few words what you're doing, then continue.
```

   Measured: roughly halved the longest silent stretch, with no noticeable token
   or time cost. Leave earlier reminders in `messages`; removing or rewording one
   invalidates later thinking blocks.

3. System prompt, for interactive use:

```text
Before you start, say in a line what you're about to do; brief updates while you work help the user follow along. Close with a short recap that stands on its own (what you found, what you did, and what's next), so a reader who only sees the last message has the full picture.
```

   Measured: a message before every first tool call, about 20% more output tokens.

4. If the reminder in fix 2 isn't possible:

```text
Every few tool calls, give the user a one-line update on where things stand.
```

   Expect runs of several tool calls between updates even so.

## 6. Too many subagents

Symptom: subagent spawns make up much of session cost.

Behavior: with a minimal subagent tool it rarely delegates on short tasks; it
delegates readily where prompts invite it. At `xhigh` and `max` it may spawn
subagents to review its own work.

Fix: change the subagent **tool description**, and only if it over-delegates. The
description should state what a subagent adds to session cost, when delegation is
and isn't worth it, and how to brief a subagent. At `high`, a longer cost-focused
description roughly halved subagent count.

Also check the default subagent model (this skill recommends Sonnet 5.6), and remove standing delegation lines in
system prompts, skills or agent files. It works well as planner and orchestrator.

## 7. Caution piles up

Symptom: needless approval requests, or routine work held back. Seen mainly in
multi-agent setups with accumulated memory, notes and instruction files.

Fix:
- Delete notes that no longer apply (e.g. an outdated "never retry").
- Name the steps that need no approval, rather than "act more freely".
- Remove or narrow stopping conditions such as "stop and review at the first
  error".
- Write exceptions explicitly: "ask for approval before deleting files", not
  "never delete files".
- Keep a real confirmation step for risky actions.
- If a system is stuck, consider restarting with trimmed memory.

## 8. Final reports hard to follow

Symptom: final reports are hard to follow for readers who didn't see the tool
calls.

Fix (system prompt; adjust for the readers):

```text
# Communicating clearly
Write for an intelligent but low-context reader. The person reading has not seen your tool calls, your reasoning or the files you opened, and may be switching in from other work. Messages should generally be self-contained: the reader should understand what you mean without having to dig for other context. Put the key points in the first few sentences. Practice progressive disclosure in your sentence order, and do not use undefined references and ideas in line 1 that won't make sense until the reader reaches line 12.

Use plain words, and write in clear, understandable full sentences. Do not use a term or abbreviation that you made up during the work. Say what the thing is in a way any reader would understand. Write mostly in the style of ASD-STE100 Simplified Technical English: short sentences, one idea per sentence, active voice, and consistently using the same word for the same thing. Use a paragraph of flowing prose where ideas connect, and keep bullets for lists of separate items. Leave out unnecessary details unless the reader asks and practice concision, but do ensure that your messages have the key context. Aim to make your user-facing text as human-readable and clear as possible.
```

Measured: less dense reports, fewer semicolons, shorter sentences. Add length or
detail instructions separately if needed. Don't add hard limits like "20 words or
fewer": 5.2 follows style rules closely and the prose turns choppy.

## 9. `stop_reason: "refusal"` on benign work

Declined requests return HTTP 200 with `stop_reason: "refusal"` and
`stop_details.category`:

- `cyber`: malware or exploit development
- `cryptanalysis`: breaking deployed cryptography (legacy schemes included) and
  research on the underlying math problems
- `bio`: dangerous lab methods
- `frontier_llm`: aiding competing AI model development
- `reasoning_extraction`: reproducing internal reasoning in the response
- `general_harms`: other usage-policy areas
- `null`: no named category

What to do:
- Benign security or life-sciences work hitting `cyber`/`bio`: point the user to
  the Cyber Verification Program or Life Sciences Verification Program.
- The narrow cryptanalysis safeguard can refuse some benign math research, and the
  Cyber Verification Program does not lift it. Using cryptography in software is
  not meant to be declined.
- `reasoning_extraction`: remove prompt lines asking the model to write its
  reasoning in the response. To inspect reasoning, set `display: "summarized"`
  and read thinking blocks. Server-side fallback does not retry this category.
- Server-side fallback (beta): `fallbacks: "default"` retries a refusal on the
  model Anthropic recommends for that category.

## 10. Where to start on a migration

1. Set `effort: "high"` explicitly; run evals at `medium` and `xhigh` too.
2. Review carried-over system prompts, skills, agent files, memory, notes and
   harness text against "Lines to remove" below.
3. Run the longest agentic tasks; note early stops, needless approvals, silence,
   over-delegation, unwanted additions to existing code.
4. Add the fix for each observed behavior one at a time, and measure effect and
   token cost.

Harness edits to earlier turns (changing `system`, `tools` or earlier messages)
invalidate later thinking blocks: the Messages API returns 400 (`The block is
bound to a different conversation`), and Batches drops the blocks. Options:
context editing or compaction (keeps no earlier turns after the summary;
on-demand compaction is beta, header `compact-2026-09-04`); or
`thinking.block_binding.prefix_mismatch_behavior: "drop_block"` (beta, header
`thinking-binding-controls-2026-08-01`; worst case the model re-thinks and uses
more output tokens, so measure); otherwise keep history append-only. For tool
changes mid-session use the beta `inline-tools-2026-09-15` (or
`mid-conversation-tool-changes-2026-07-01` for changes that name a tool by
reference) instead of editing `tools`.

---

## Lines to remove or reconsider

- "Answer directly without deliberating" and other think-less lines. Remove;
  lower effort instead (section 1).
- The Opus 5.5 "treat that answer as done" lines. They cut follow-up thinking
  and made the model much less likely to flag its own earlier mistakes. Omit where
  self-correction matters.
- Standing delegation instructions, if it over-delegates (section 6).
- A large token budget written into the prompt. Removing it lowered cost at
  `high` and `xhigh` with equivalent results. (Prompt text only, not the API's
  task budgets.)
- Absolute "never" rules where approval should remain possible. Rewrite as "ask
  for approval before…" (section 7).
- Stopping conditions like "stop and review at the first error" (section 7).
- Hard style limits like "one instruction per sentence, 20 words or fewer"
  (section 8).
- Requests to write reasoning in the response (section 9).
- Stale memory or notes, such as "never retry".
- Per-turn reminders inserted by rewriting earlier messages, and mid-session
  rewrites of `system` or `tools` (section 10).
