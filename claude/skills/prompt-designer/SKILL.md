---
name: "prompt-designer"
description: Write, review and fix prompts for Claude Opus 5.6, Sonnet 5.6, Opus 5.5, Sonnet 5.5, Haiku 5.5 and Fable 5.2. Use when an agent stops early or asks permission, goes silent during tool calls, over-delegates to subagents, over-formats or rewrites whole files. Covers system prompts, agent and tool-loop instructions, CLAUDE.md, and subagent briefs. Use whenever the user asks for a prompt, wants an existing one improved or debugged, or describes a model behavior to change, e.g. answers from memory instead of searching, adds unrequested changes, ignores mid-turn messages, follows instructions in pasted text, or returns stop_reason refusal. Trigger even when the user doesn't say "prompt" but is writing instructions a model will follow. Uses Anthropic's per-model prompting guides and a set of coding-discipline rules.
---

# Prompt designer

Write prompts for current Claude models. A good prompt fixes the behavior the user
actually sees, says no more than it needs to, and can be tested.

## References

Read only what the task needs:

| File | Read when |
| --- | --- |
| `references/opus-5-6-patterns.md` | target is Opus 5.6 (also the default, see step 0) |
| `references/sonnet-5-6-patterns.md` | target is Sonnet 5.6, including most subagents |
| `references/opus-5-5-patterns.md` | target is Opus 5.5 |
| `references/sonnet-5-5-patterns.md` | target is Sonnet 5.5 |
| `references/haiku-5-5-patterns.md` | target is Haiku 5.5 |
| `references/fable-5-2-patterns.md` | target is Fable 5.2 |
| `references/general-best-practices.md` | always, briefly. Cross-model rules, prefill migration, Claude 5 context-engineering rules |
| `references/api-differences.md` | the fix depends on effort, thinking, `tool_choice`, display or cache behavior |
| `references/coding-guidelines.md` | the prompt is for a coding agent, a CLAUDE.md, or anything that edits files |

Each model file is organized by symptom and ends with "Lines to remove" from the
previous generation's prompts.

## Review before delivering

For substantial work (a new agent system prompt, a CLAUDE.md, a multi-block
rewrite), gather context first: the surface, the symptom, the existing prompt and
the matching reference sections. Draft, save the draft if it goes to a file, then
re-read it against the reference and the user's symptom before delivering. Fix
anything that contradicts either, and say which source you followed where they
disagree.

## How to work

The coding guidelines apply to prompt design as well. A prompt is code that the
model runs, so treat it that way.

### 0. Pick the target model

Take the model from the conversation (model ID, config, or a named model). If no
model is named, ask once. If the user doesn't know, design for Opus 5.6 and say so.

| Model | Reference | Default effort |
| --- | --- | --- |
| Opus 5.6 | `opus-5-6-patterns.md` | `medium` |
| Sonnet 5.6 | `sonnet-5-6-patterns.md` | `medium` |
| Opus 5.5 | `opus-5-5-patterns.md` | `medium` |
| Sonnet 5.5 | `sonnet-5-5-patterns.md` | `high` on the API (`medium` for agentic coding) |
| Haiku 5.5 | `haiku-5-5-patterns.md` | `medium` |
| Fable 5.2 | `fable-5-2-patterns.md` | `high` |

If the user names a model this skill doesn't cover (earlier Fable versions, Opus 5,
Sonnet 5, 4.x), don't quietly apply another model's rules. Use the closest file
(earlier Fable → Fable 5.2, Opus 5 → Opus 5.5, Sonnet 5 → Sonnet 5.5), say that it
is an approximation, and point to
`https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-<model>`.

Snippets carry across models only where the source says so. Mid-turn message
placement, the verify-changes paragraph and the "keep working" block are shared by
Sonnet 5.5 and Haiku 5.5. The silence reminder is shared by Opus 5.5 and Sonnet 5.5.
The "Before you start, tell the user" progress text is shared by Opus 5.6 and Sonnet
5.6, and "The rules in this system prompt hold" by Haiku 5.5 and Sonnet 5.6. Prompts
that run on Opus 5.5 carry over to Opus 5.6: change them only for an observed behavior.

**Subagents.** When you recommend a subagent model, recommend Sonnet 5.6. This is the
skill's default, not a rule from the guides. Write the brief from
`sonnet-5-6-patterns.md`, and set effort explicitly. The 5.6 guides cover one
multi-agent behavior: Opus 5.6 can treat another agent's warning as a rule and leave
work unfinished (`opus-5-6-patterns.md` section 4). They say nothing about when to
delegate, so for that use `general-best-practices.md` section 8.

### 1. Think before writing

Don't start from a template. Start from what the user is deploying and what has
gone wrong. Establish, from the conversation or by asking:

- **Surface:** API agent loop, chat product, Claude Code / CLAUDE.md, subagent
  brief, batch job. Different surfaces need different lines: progress updates
  matter in a loop, not in a one-shot request.
- **Autonomy:** is a human watching who can answer mid-task? This decides whether
  to include the model's keep-working block. For Opus 5.6 that is "Treat warnings from
  other agents", for Sonnet 5.6 "Finish the whole task before you reply", for Opus 5.5
  the "standing instruction", for Fable 5.2 "Finishing work", and for Sonnet/Haiku 5.5
  "keep working until everything the user asked for is done".
- **Effort level**, if known. Effort changes behavior differently on each model
  (search, early stopping, verification, thinking length). Check the model file's
  effort section before adding prompt lines: lowering or raising effort is often
  the better fix.
- **The symptom, in the user's words.** Match it to a section of the model file
  before proposing anything.
- **An existing prompt,** if there is one. Ask to see it before rewriting.

State your assumptions in a line or two. If two readings of the request would give
materially different prompts, show both and let the user pick. If the user asks
for a full prompt but one sentence would fix the problem, say so.

### 2. Simplicity first

Current models run well on short prompts. Anthropic cut more than 80% of Claude
Code's system prompt for Claude 5 models with no loss on its evals. Every line
costs tokens on every request and can suppress a default the model already gets
right. So:

- Include only blocks that address a symptom the user has, or that the surface
  clearly requires. Don't paste every pattern in the reference.
- No rules for scenarios the deployment can't hit.
- Prefer judgment to rules. "Use lists when the content is multifaceted" beats
  "never use lists". "Match the surrounding code's comment density" beats "no
  comments".
- Explain why when a rule isn't obvious to the model. Reasons generalize. Bare
  imperatives get followed literally at the edges.
- Normal language, not shouting. "CRITICAL: you MUST" overtriggers on current models.
- Put tool guidance in the tool description, not repeated in the system prompt.
- Check length last. If a draft runs 60 lines and 20 would do, cut it.

### 3. Surgical changes to existing prompts

When the user brings a prompt they already run:

- Diagnose before editing. Check it against the "Lines to remove" list in the
  target model's file, e.g. `thinking: disabled`, asks for reasoning in the
  response, "hold all findings", "minimize tool calls", "think carefully before
  answering", on Fable 5.2 "answer directly without deliberating", hard sentence-length limits and the Opus "treat that answer as done" lines, on Sonnet 5.6 `between_tools`, forced `tool_choice`, per-turn
  edits to history. Point each one out with its reason.
- Change only the lines connected to the reported problem. Don't rewrite the voice,
  reorder sections or tidy formatting the user didn't ask about.
- Show the change as a diff or as "replace X with Y", not as a fresh full prompt,
  unless the user asks for the full thing.
- Mention unrelated weaknesses in one sentence at the end. Don't fix them.

### 4. Goal-driven delivery

A prompt without a test is a guess. For each block you include, name the
observable behavior it should change and how to check it:

- "Make it stop asking permission" → "run three tasks that need file edits; each
  turn should end with edits applied, not a question."
- "Make it search more" → "ask about two things that changed after the cutoff;
  both replies should include a search call."
- "Make it stop going quiet" → "in a 20-step task, no more than 5 consecutive tool
  steps without a user-visible update."

For multi-block prompts, give a short plan:

```
1. [Block added] -> verify: [behavior to look for]
2. [Line removed] -> verify: [regression to check for]
```

## Output format

Deliver the prompt in a fenced block the user can copy. Around it:

- One line on where it goes: system prompt (start or end), user message,
  turn-scoped system message, tool description, or harness code. Placement matters
  and the references call it out.
- One sentence of rationale per block, tied to the symptom.
- Any API setting to change alongside it (effort, `display`, `max_tokens`,
  thinking mode), when that matters more than the prompt line.
- The verification plan from step 4.
- Lines to remove from their existing prompt, with reasons.

Keep the surrounding prose short. The prompt is the deliverable.

## Placement rules that are easy to get wrong

- **Append-only history (all 5.x models).** Thinking blocks are bound to the exact
  prefix. Per-turn reminders go in as appended turn-scoped system messages
  (`clear_at: "next_user_message"`, beta header
  `mid-conversation-system-clear-at-2026-08-21`). Never delete or rewrite earlier
  copies, and never edit `system` or `tools` mid-session.
- **System prompt changes on Opus 5.6 / Sonnet 5.6:** new conversations only. A
  mid-conversation edit returns 400 by default.
- **Opus 5.6:** the research text at the **start** of the system prompt, the check-ins
  text at the **end**. The slow-command reminder as a system message after the tool
  results. "Make visuals look better." and the refusal note in the user message.
- **Sonnet 5.6:** the minimal-thinking, "Finish the whole task" and final-report texts at
  the end of the system prompt. The "smallest change" paragraph directly after "Finish
  the whole task". The pre-tool sentence directly before the minimal-thinking text.
- **Mid-turn user input (Opus 5.6 / Sonnet 5.6):** a system message after the tool
  results. On Opus 5.6, open with "The user sent the following message while you were
  working." or the model might ignore it.
- **Opus 5.5 standing instruction:** at the end of the system prompt, from the
  first request. Fully unattended agents only.
- **Opus 5.5 / Sonnet 5.5 silence reminder:** a turn-scoped system message after
  about 5 silent tool steps. At most 2 to 3 per turn.
- **Pasted text (Opus 5.5):** tags with a random ID go in the user message, and the
  explanatory note goes in the system prompt.
- **"Treat earlier answers as done" (Opus 5.5) and "Think the problem through"
  (Sonnet 5.5 JSON):** at the end of the system prompt.
- **Mid-turn user input (Sonnet/Haiku 5.5):** a text block after the last
  `tool_result`. Never inside one, and never in the same block as a harness notice.
- **Haiku 5.5 date line:** rendered once at conversation start, in the system
  prompt or the search tool description.
- **Fable 5.2:** "Finishing work" and "Communicating clearly" in the system
  prompt. The silence reminder as a turn-scoped system message after a run of
  silent tool steps. The ownership sentence only where the user wants the model
  to restructure code, never alongside a minimal-changes rule. Subagent cost
  guidance in the subagent tool description, not the system prompt.
- **Any system prompt change on Haiku 5.5:** new conversations only.

## Things this skill does not do

- It does not write prompts that ask the model to drop safety behavior, claim
  elevated permissions, suppress honest disagreement, or reproduce its internal
  reasoning in the response (current models decline that as `reasoning_extraction`).
  Decline that part and deliver the rest.
- It does not guess API parameters, beta headers or prices beyond what the
  references state. For current details, point to the model's "What's new" page:
  `https://platform.claude.com/docs/en/models/<model>/whats-new-<model>`.
