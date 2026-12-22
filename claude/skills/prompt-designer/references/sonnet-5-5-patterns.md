# Claude Sonnet 5.5 prompting patterns

Condensed from Anthropic's "Prompting Claude Sonnet 5.5" guide, with API facts
from "What's new in Claude Sonnet 5.5". Organized by symptom. Copy snippets as
written unless the section says to adapt them.

Sources (verified 2026-12-14):
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5
- https://platform.claude.com/docs/en/models/sonnet-5-5/whats-new-sonnet-5-5

Model ID `claude-sonnet-5-5`. Sonnet 5 prompts should work unchanged. For the
hardest long-horizon work the guide points to an Opus model instead.

## Contents

1. Effort calibration
2. Stops to check in before a coding task is done
3. Adds unrequested tests, docs, files
4. Extra review rounds and reviewer subagents at `xhigh`/`max`
5. Starts building when asked for ideas
6. Integration ran with thinking off
7. JSON answers to multi-step tasks are wrong or don't parse
8. Long agentic turns look silent
9. Answers from training data instead of searching
10. Mid-turn user messages ignored or flagged as injection
11. Reports code done without running a check
12. Tool called with wrong case or a slightly wrong parameter name
13. Dense charts and technical drawings
14. `stop_reason: "refusal"`
15. Lines to remove from Sonnet 5 era prompts

---

## 1. Effort calibration

- Levels are recalibrated, so the same name doesn't give the same thinking as on
  Sonnet 5. Run a fresh sweep.
- The API default is `high`. Agentic coding and multistep tool use: start at
  `medium` for well-specified tasks and move to `high` for harder ones. Chat and
  other latency-sensitive work: start at `medium` or `low`.
- At `low` the model can skip verification (section 11). At `low` and `medium`, on
  long agentic tasks, it checks in more often (section 2).
- For agentic coding set `max_tokens: 128000` and stream. Thinking counts toward it.
- Use `xhigh`/`max` only where you have measured a gain. `between_tools` isn't
  accepted at those levels.
- Asking for less thinking in the system prompt is unreliable. Lower effort instead.
- Per-message effort (beta) keeps the cache. It requires adaptive thinking and
  returns 400 with `between_tools`.

## 2. Stops to check in before a coding task is done

Typical at `low`/`medium`: it confirms a plan, asks something it could answer
itself, or stops after one part. Try higher effort first. Otherwise add this to
the system prompt:

```text
Keep working until everything the user asked for is done, and only stop to ask when you can't go on without the user or before a risky step.

When the work the user asked for is done and checked, stop and report. Don't add features, tests, files, docs, or refactors that weren't asked for. If you think one would help, mention it at the end instead of doing it.
```

Sessions at `low`/`medium` then run longer and cost more. Keep your own rules for
risky or irreversible actions next to it.

## 3. Adds unrequested tests, docs, files

It does this at every effort level, and more at higher effort. The requested
change itself stays close to the ask, and most teams welcome the extras. To limit
changes to what was asked, add **only the second paragraph** of the section 2
block (starting "When the work the user asked for is done"). At `xhigh`/`max` that
paragraph also makes changes smaller overall.

## 4. Extra review rounds and reviewer subagents at `xhigh`/`max`

Run routine work at `high` or below. If you want `xhigh`/`max` but aimed at the
task itself, add:

```text
When the work the user asked for is done and its checks pass, stop and report. Don't start extra rounds of review or hardening on your own, and don't launch reviewer subagents unless the user asked for a review. If you think a deeper review is worth doing, say so at the end.
```

At `max`, Anthropic measured this stopping reviewer subagents and cutting cost
about a third with no change in quality.

## 5. Starts building when asked for ideas

```text
When the user asks for ideas, options, or a plan, give them that and stop. Don't start building or changing anything until they say to go ahead.
```

## 6. Integration ran with thinking off

`thinking: {"type": "disabled"}` returns 400. Use `thinking: {"type": "between_tools"}`.
It is the lowest setting and turns off up-front thinking.

- Allowed at `low`/`medium`/`high` only. At `xhigh`/`max` it returns 400. With
  `between_tools`, effort can't change mid-conversation.
- It takes no other fields. `display`, `budget_tokens` or `block_binding` sent with
  it return 400.
- **Remove** any instruction telling the model not to think. Such instructions
  make internal XML tags more likely to leak into visible output.
- Read blocks by `type`. Pass progress-update `thinking` blocks back unchanged.
- In requests without tools, `between_tools` means no thinking at all. For
  reasoning tasks use adaptive thinking (section 7).

## 7. JSON answers to multi-step tasks are wrong or don't parse

Applies to totals, rules, rankings and similar tasks returned as JSON. Prefer
structured outputs.

- With structured outputs and adaptive thinking, add at the **end of the system
  prompt**:

```text
Think the problem through before you answer.
```

  At `high` this gets close to `xhigh` accuracy. Alternatively run at `xhigh`.
- Use adaptive thinking here, not `between_tools`. The line has no effect under
  `between_tools`.
- At `low`/`medium` with structured outputs, the model can think until it hits
  `max_tokens`. Treat any `stop_reason: "max_tokens"` as failed, even if the JSON
  is valid, and retry.
- Without structured outputs, the model often works the problem out in text and
  puts the JSON at the end. Parse the **last** complete JSON value from the `text`
  blocks. Don't take everything from the first `{` to the last `}`. Validate the
  fields and retry once.

## 8. Long agentic turns look silent

Notes longer than a sentence or two come back as progress-update `thinking`
blocks, which are empty at the default display.

1. Set `display: "updates"` (beta header `thinking-display-updates-2026-08-18`).
   Under `between_tools` the summaries come back without it.
2. **Remove** "hold all findings for the final response" style lines. Then, if
   you want updates at set points, ask for them in the system prompt.
3. For verbatim mid-turn content, declare a send-message tool in the first request.
4. Harness reminder after about 5 silent tool steps, as a turn-scoped system
   message. Append it and leave it. Stop after 2 to 3:

```text
The user hasn't heard from you in a while: say in a few words what you're doing, then continue.
```

Don't send it often. Frequent harness text after tool results can be read as
prompt injection (section 10).

## 9. Answers from training data instead of searching

First **remove** lines such as "only use tools when strictly necessary" or
"minimize tool calls". Then, if the product has a search tool:

```text
Use the search tool to check specifics that may have changed since your training, such as what is allowed, required, or charged, even when you feel confident. For researched work such as a report or a comparison, gather current sources rather than writing from your training knowledge.
```

## 10. Mid-turn user messages ignored or flagged as injection

Cause: user text that arrives right after a tool result, or inside one, looks like
injection to the model.

- Never put user text inside a `tool_result` block.
- Append the user's words as a text block after the last `tool_result` in the same
  user message.
- Keep harness notices in a separate mid-conversation system message. Never put a
  notice and the user's words in the same block.
- In interactive sessions, don't add your own token or budget countdown after tool
  results. Task budgets (beta) haven't been seen to cause this.

## 11. Reports code done without running a check

Seen at `low`. Add:

```text
When you change code that can be run, built, or type-checked, run a real check that exercises the change before reporting it done: the project's tests, type-checker, or build, or the changed command itself. A syntax-only check, or a check command that failed to start, does not count; if all that is missing is the project's declared dependencies, install them with its own package manager and lockfile (for example, npm install or pip install -r requirements.txt), never through sudo or the system package manager, unless told not to. Only if no real check can run here, say which one you did not run and why instead of reporting the change as done.
```

## 12. Tool called with wrong case or a slightly wrong parameter name

This is a harness fix. Accept the call when the match is unambiguous (`bash` for
`Bash`), or return `is_error: true` naming the exact expected name. The model
usually corrects itself on the next turn.

## 13. Dense charts and technical drawings

Give it crop/zoom/code tools. For charts, tools at `high` beat no tools at `max`.
For technical drawings, tools help only from `high` up.

## 14. `stop_reason: "refusal"`

Categories: `cyber`, `bio`, `frontier_llm`, `reasoning_extraction`, `general_harms`.
Server-side fallback (beta) retries only `cyber` and `frontier_llm`, and it retries
them on Sonnet 5. Remove prompt lines that ask for reasoning in the response and
read `display: "summarized"` thinking instead.

## 15. Lines to remove from Sonnet 5 era prompts

- `thinking: {"type": "disabled"}`: use `between_tools` (section 6).
- "Don't think" instructions (section 6).
- "Hold all findings for the final response" (section 8).
- "Only use tools when strictly necessary" / "minimize tool calls" (section 9).
- Instructions to write reasoning in the response (section 14).
- `tool_choice` `any`/`tool`: returns 400. Use `auto` plus strict tool use.
- Per-step harness countdowns after tool results in interactive sessions (section 10).
