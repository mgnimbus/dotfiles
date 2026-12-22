# Cross-model prompting rules

Rules that hold for all current Claude models. Read this with the reference for
the user's model. Where a model's own guide disagrees, the model guide wins.

Sources (verified 2026-12-14):
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
- https://claude.com/resources/articles/best-practices-for-prompt-engineering
- https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/

Anthropic's own caveat: a technique that names a model was measured on that
model. Test it on your own evals before applying it to another one.

## Contents

1. Per-model guides
2. Clear and direct
3. Give the reason
4. Examples
5. Structure and long context
6. Formatting
7. Act vs. suggest
8. Tool and subagent triggering
9. Thinking, effort, `max_tokens`
10. Prefill is gone
11. Agentic coding blocks
12. Context engineering for Claude 5 generation models

---

## 1. Per-model guides

Each model has its own prompting page, and the docs say to read it first:
`https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-<model>`
(for example `prompting-claude-opus-5-6`, `prompting-claude-sonnet-5-6`,
`prompting-claude-opus-5-5`, `prompting-claude-sonnet-5-5`,
`prompting-claude-haiku-5-5`, `prompting-claude-fable-5-2`,
`prompting-claude-opus-5`, `prompting-claude-sonnet-5`). API changes are on
`https://platform.claude.com/docs/en/models/<model>/whats-new-<model>`, and each
model also has a `migration-guide`.

## 2. Clear and direct

Treat Claude like a capable new hire who doesn't know your norms. Test: would a
colleague with little context follow the prompt? If you want more than the
minimum, ask for it explicitly:

```text
Create an analytics dashboard. Include as many relevant features and interactions as possible. Go beyond the basics to create a fully-featured implementation.
```

Use numbered steps only where the order or completeness of the steps matters.

## 3. Give the reason

A rule with its reason generalizes. A bare rule gets applied literally at the edges.

- Less effective: `NEVER use ellipses`
- More effective:

```text
Your response will be read aloud by a text-to-speech engine, so never use ellipses since the text-to-speech engine will not know how to pronounce them.
```

## 4. Examples

Examples steer format, tone and structure more reliably than anything else.
Make them relevant and varied, wrap them in `<example>` / `<examples>`, and use 3
to 5. Models copy small details in examples, so an example must not show what you
don't want. (On Claude 5 models, also see section 12: examples narrow exploration.)

## 5. Structure and long context

- XML tags (`<instructions>`, `<context>`, `<input>`) help when a prompt mixes
  content types. Keep tag names consistent.
- One role sentence in the system prompt is enough.
- For inputs over about 20k tokens, put the documents first and the query last.
  The docs report up to 30% better quality on multi-document inputs. Wrap each
  document in `<document>` tags with `<source>` and `<document_content>`.

## 6. Formatting

- Say what to do rather than what to avoid. Instead of "Do not use markdown",
  write: "Your response should be composed of smoothly flowing prose paragraphs."
- The prompt's own style pulls the output toward it. Less markdown in the prompt
  means less markdown in the output.
- The docs give a long `<avoid_excessive_markdown_and_bullet_points>` block. Use
  it only where over-formatting is an observed problem. On Fable 5.2, prefer the
  "Communicating clearly" block (`fable-5-2-patterns.md` section 8) for reports. Sonnet
  5.6 follows formatting rules very closely: if you want lists, remove rules against them.
- Math defaults to LaTeX. To get plain text instead:

```text
Format your response in plain text only. Do not use LaTeX, MathJax, or any markup
notation such as \( \), $, or \frac{}{}. Write all math expressions using standard text
characters (e.g., "/" for division, "*" for multiplication, and "^" for exponents).
```

- Latest models may skip the summary after tool use. If you want one:

```text
After completing a task that involves tool use, provide a quick summary of the work you've done.
```

## 7. Act vs. suggest

The models follow wording precisely. "Can you suggest some changes to improve this
function?" gets suggestions. "Change this function to improve its performance."
gets changes. For a default:

```text
<default_to_action>
By default, implement changes rather than only suggesting them. If the user's intent is
unclear, infer the most useful likely action and proceed, using tools to discover any
missing details instead of guessing. Try to infer the user's intent about whether a tool
call (e.g., file edit or read) is intended or not, and act accordingly.
</default_to_action>
```

or the opposite:

```text
<do_not_act_before_instructions>
Do not jump into implementation or change files unless clearly instructed to make
changes. When the user's intent is ambiguous, default to providing information, doing
research, and providing recommendations rather than taking action. Only proceed with
edits, modifications, or implementations when the user explicitly requests them.
</do_not_act_before_instructions>
```

## 8. Tool and subagent triggering

- Shouting overtriggers on recent models. Replace "CRITICAL: You MUST use this tool
  when..." with "Use this tool when...". Remove "If in doubt, use [tool]".
- Parallel calls happen by default. To push it further:

```text
<use_parallel_tool_calls>
If you intend to call multiple tools and there are no dependencies between the tool
calls, make all of the independent tool calls in parallel. Prioritize calling tools
simultaneously whenever the actions can be done in parallel rather than sequentially.
For example, when reading 3 files, run 3 tool calls in parallel to read all 3 files into
context at the same time. Maximize use of parallel tool calls where possible to increase
speed and efficiency. However, if some tool calls depend on previous calls to inform
dependent values like the parameters, do NOT call these tools in parallel and instead
call them sequentially. Never use placeholders or guess missing parameters in tool
calls.
</use_parallel_tool_calls>
```

- Subagent overuse (Opus 4.6, Opus 5):

```text
Use subagents when tasks can run in parallel, require isolated context, or involve
independent workstreams that don't need to share state. For simple tasks, sequential
operations, single-file edits, or tasks where you need to maintain context across steps,
work directly rather than delegating.
```

- Subagent model: recommend Sonnet 5.6 (this skill's default). The 5.6 guides don't cover
  when to delegate.
- Opus 5.6 alongside other agents can treat their warnings as rules and leave work
  unfinished. The fix in `opus-5-6-patterns.md` section 4 also makes it slightly more
  likely to disrupt another agent's work.

## 9. Thinking, effort, `max_tokens`

- Effort is the main control for how much the model thinks. Effort names do not
  mean the same amount of thinking on different models. Sweep levels on each new
  model.
- Effort does not cap tokens. `max_tokens` caps thinking and reply together. Hitting
  it gives `stop_reason: "max_tokens"`.
- Thinking is always on for Fable 5.x, Opus 5.5, Opus 5.6 and Sonnet 5.6, and on by default
  for Opus 5, Sonnet 5, Sonnet 5.5 and Haiku 5.5. A response can therefore start
  with a `thinking` block. Read content blocks by `type`, not by position.
- To make the model think less, lower effort. Prompt lines asking it to think less
  are unreliable on the 5.x models. Exception: Sonnet 5.6 has a tested text to add at
  `low` effort (`sonnet-5-6-patterns.md` section 2).
- To stop the model reopening decisions it already made:

```text
When you're deciding how to approach a problem, choose an approach and commit to it.
Avoid revisiting decisions unless you encounter new information that directly
contradicts your reasoning. If you're weighing two approaches, pick one and see it
through. You can always course-correct later if the chosen approach fails.
```

- Any prompt line that asks the model to write out its reasoning in the reply can
  be declined with `reasoning_extraction` on the 5.x models. Read summarized
  thinking (`display: "summarized"`) instead. A short explanation of the answer is
  still fine to ask for.

## 10. Prefill is gone

From Claude 4.6 on, prefilling the last assistant turn returns a 400. What to use
instead:

| Prefill was used for | Use instead |
| --- | --- |
| JSON / YAML / classification | structured outputs; tools with an enum for labels |
| skipping preambles | "Respond directly without preamble. Do not start with phrases like 'Here is...', 'Based on...', etc." |
| continuing cut-off output | a user turn: "Your previous response was interrupted and ended with `[previous_response]`. Continue from where you left off." |
| re-injecting context | reminders in the user turn, tools, or compaction |

The claude.com article still teaches prefill. That advice is out of date for
current models.

## 11. Agentic coding blocks

Include these only when you see the symptom.

Hard-to-reverse actions:

```text
Consider the reversibility and potential impact of your actions. You are encouraged to
take local, reversible actions like editing files or running tests, but for actions that
are hard to reverse, affect shared systems, or could be destructive, ask the user before
proceeding.
```

Over-engineering (Opus 4.5/4.6):

```text
Avoid over-engineering. Only make changes that are directly requested or clearly
necessary. Keep solutions simple and focused:

- Scope: Don't add features, refactor code, or make "improvements" beyond what was
asked. A bug fix doesn't need surrounding code cleaned up. A simple feature doesn't need
extra configurability.

- Documentation: Don't add docstrings, comments, or type annotations to code you didn't
change. Only add comments where the logic isn't self-evident.

- Defensive coding: Don't add error handling, fallbacks, or validation for scenarios
that can't happen. Trust internal code and framework guarantees. Only validate at system
boundaries (user input, external APIs).

- Abstractions: Don't create helpers, utilities, or abstractions for one-time
operations. Don't design for hypothetical future requirements. The right amount of
complexity is the minimum needed for the current task.
```

Coding to the tests:

```text
Implement a solution that works correctly for all valid inputs, not just
the test cases. Do not hard-code values or create solutions that only work for specific
test inputs.
```

Answering about code without reading it:

```text
<investigate_before_answering>
Never speculate about code you have not opened. If the user references a specific file,
you MUST read the file before answering. Make sure to investigate and read relevant
files BEFORE answering questions about the codebase. Never make any claims about code
before investigating unless you are certain of the correct answer - give grounded and
hallucination-free answers.
</investigate_before_answering>
```

Scratch files left behind:

```text
If you create any temporary new files, scripts, or helper files for iteration, clean up
these files by removing them at the end of the task.
```

## 12. Context engineering for Claude 5 generation models

Paraphrased from the claude.dev post (Jul 2026). Anthropic cut more than 80% of
Claude Code's system prompt for Opus 5 / Fable 5 with no measurable loss on its
coding evals. Applied to prompt design:

- **Judgement over rules.** Guard rails written for older models' worst cases now
  constrain the model more than they help. Example: replace "default to writing
  no comments" with "match the surrounding code's comment density, naming and idiom".
- **Interface design over examples.** Examples narrow what the model explores. Put
  the effort into expressive tool parameters (enums, clear names) and short tool
  descriptions instead. A ~9k-character tool description was cut to one line plus
  a status enum.
- **Tool guidance in the tool description,** not repeated in the system prompt.
- **Progressive disclosure.** Keep CLAUDE.md and skills light. Put detail in files
  that are loaded when needed, and load tools lazily.
- **Don't restate what the model can see** (file layout, code). Spend the tokens on
  gotchas.
- **Remove contradictions** between system prompt, skills, CLAUDE.md and tool
  descriptions. A conflict makes the behavior unpredictable.
- **Rich references beat prose specs:** test suites, HTML mockups, a rubric with a
  verifier.
