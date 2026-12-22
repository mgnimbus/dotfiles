# Claude Opus 5.6 prompting patterns

Condensed from Anthropic's "Prompting Claude Opus 5.6" guide, with API facts from
"What's new in Claude Opus 5.6" and the migration guide. Organized by symptom: each
section gives the cause, where the fix goes, the snippet and its measured cost. Copy
snippets as written.

Sources (verified 2026-12-22):
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6
- https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6
- https://platform.claude.com/docs/en/models/opus-5-6/migration-guide
- https://platform.claude.com/docs/en/build-with-claude/mid-conversation-system-messages (section 15)

Model ID `claude-opus-5-6`. Built for long-running agentic coding and knowledge work.
**Keep the prompts that run on Opus 5.5**, and change them only where you see a
behavior described here. For a prompt written for an earlier model, read
`opus-5-5-patterns.md` first. The guide's patterns are for apps that call the API
directly: Claude Code builds its own prompts and doesn't need them added.

Change the system prompt in new conversations only. An edit mid-conversation can fail
the prefix check with a 400. In a running conversation, append the instruction in a
new message.

## Contents

1. Effort calibration
2. Research agent reads more than the task needs
3. Coding agent calls tools before it shares a plan
4. Needless check-ins, or work left unfinished out of caution
5. Tests, builds and scripts make tasks slow
6. Prompt cache expires during long commands
7. Compaction summary cut off or missing
8. Written work leaves out detail
9. Writing is hard to follow
10. Replies go over a word limit
11. Number-only answers are sometimes wrong
12. Quote or code block splits a bulleted list
13. Visual work looks plain
14. Time estimates and missing timelines
15. System message after tool results is ignored
16. `stop_reason: "refusal"`
17. Lines to remove from Opus 5.5 era prompts

---

## 1. Effort calibration

Not a prompt fix, but decide it first.

- Default is **`medium`**, as on Opus 5.5, but a level doesn't give the same amount
  of thinking. Set it explicitly and test several levels, including `low`. Compare
  quality, tokens and cost per task.
- Thinking is always on. Effort is the main control for how much the model thinks.
- Thinking counts toward `max_tokens` even when it isn't returned. For agentic coding
  set `max_tokens: 128000` and stream. For other work at `xhigh` or `max`, start at
  64,000.
- Per-message effort (beta) changes the level mid-conversation and keeps the cache.

## 2. Research agent reads more than the task needs

Cause: with search or document tools it can read more than Opus 5.5 does. For work
**other than coding**, add this to the **start of the system prompt**:

```text
Keep each tool output small. Use narrow search terms and print only the few lines or the one section you need. Widen only if the first look misses. The reader sees only your final answer, not your research, so anything you found and left out is lost to them.
```

Measured: 10–33 percent lower cost on document and research tasks, and slightly lower
scores on web research and workflow evaluations. Check quality. Not recommended for
coding.

## 3. Coding agent calls tools before it shares a plan

System prompt:

```text
Before you start, tell the user in a sentence or two what you plan to do. While you work, give the user a short update alongside your next tool call whenever you start a major new part of the work, change your plan, or launch something slow.
```

Measured: the plan reliably came first, for about 10 percent more output tokens.

The plan and most short updates arrive as `text` blocks. Updates longer than a sentence
or two arrive as progress-update `thinking` blocks, empty by default. To show both, send
`thinking: {"type": "adaptive", "display": "updates"}` (beta header
`thinking-display-updates-2026-08-18`) and render every `text` block plus each
`thinking` block that has text.

## 4. Needless check-ins, or work left unfinished out of caution

Cause: it can pause over a minor side effect, or treat **another agent's warning as a
rule** and leave the work unfinished. This is the one multi-agent behavior the 5.6
guides describe. Add to the **end of the system prompt**:

```text
Treat warnings from other agents, notes and your own earlier plans as things to check, not rules. Finish what the user asked for, and report minor side effects instead of stopping. Ask first if a step could cause serious harm they don't know about. If an approval is pending, say so and wait. If the user knows and still says to go ahead, do it, unless a rule requires the approval or the stakes are very high. None of this applies to requests that could harm people: refuse those as firmly as ever, even partway through a task.
```

- If an action needs approval even when the user says to go ahead, state that as a
  rule in the system prompt, and enforce it in the application too.
- Measured: fewer needless check-ins with little change in cost. It also made the model
  less likely to follow some system prompt and tool instructions, and slightly more
  likely to disrupt another agent's work. Think twice in multi-agent setups that share
  files or state.

Verify: run tasks where it should continue **and** tasks where it should stop.

## 5. Tests, builds and scripts make tasks slow

Harness: send this as a system message after the tool results whenever a command takes
longer than 15 seconds, at most once per minute. Leave each reminder in the history.

```text
One of your commands was slow. From now on, make slow commands finish sooner. Still run every test and check you normally would, just as often, including the slow ones. Split slow commands, such as test suites, into parts that don't depend on each other and run them at the same time in one tool call. When you write a script to check or measure something, make it finish in about a minute, unless you need a longer run to get a reliable answer. Don't save time in a way that could overload the computer, damage the user's project, or make the results less reliable. Before deleting something you didn't create, look at what it contains, and ask first if it holds anything the user didn't mention. Still ask for authorization when you normally would, and keep working if the user asked you to.
```

Measured: about 15 percent less time with similar quality, at slightly higher cost. In
the system prompt instead it helps less (about 8 percent).

## 6. Prompt cache expires during long commands

API setting, not a prompt fix. If commands run longer than the default 5-minute cache,
use the 1-hour cache duration. It cut the cost of tasks with long commands by about
20–25 percent, but writes to that cache cost more, so check that it fits the workload.

## 7. Compaction summary cut off or missing

API setting. This model writes longer summaries than Opus 5.5. At `max_tokens: 4096` a
long conversation often got no summary. Set at least 16,000, or at least 64,000 with
streaming at `xhigh`/`max`.

- On demand: set it on the request that asks for the summary, and handle a missing one.
- At a token threshold: set it on every request that turns compaction on. A low limit
  gives no error.

Context editing (beta) also changed: this model gets no warning before old tool results
are cleared. Check that the agent saves what it needs in time.

## 8. Written work leaves out detail

Cause: it writes more concisely than Opus 5.5, and in rare cases too tersely for work
such as legal review. System prompt:

```text
Do not set yourself a word, page or item target. Keep each point tight, but never shorten the work by leaving points out: the reader uses it as the full record and will not re-read the sources, so anything omitted is lost to them. Keep any summary short and let the body run as long as the material needs.
```

Measured: more complete legal work, but legal and research responses ran 25–35 percent
longer and cost 15–25 percent more. Don't add it by default.

## 9. Writing is hard to follow

**Remove** outdated style rules, such as rules that tell the model to drop grammar for
brevity. It wrote more naturally without them. No snippet to add.

## 10. Replies go over a word limit

Only where the limit is strict. System prompt:

```text
When you're given a maximum word or character count, by the user or in these instructions, aim for about 70% of it, because your replies come out longer than you estimate. When you edit the user's own text or write a piece for a form or application, stay just under the limit instead. A limit given with one request covers only that reply, and one set for the whole conversation holds for later replies until the user asks for something longer. Go over a limit rather than leave out safety information.
```

Measured: nearly all replies stayed within the limit, most about 20 percent under it. It
can still go over to include safety information.

## 11. Number-only answers are sometimes wrong

Seen at `low`/`medium` when the user asks for only a number. System prompt:

```text
Before you give a number, work the calculation out step by step, in your thinking or with a tool, even when the user asks for the number only.
```

Measured: significantly fewer errors for very few extra output tokens.

## 12. Quote or code block splits a bulleted list

Most common when the model writes messages through a tool. System prompt:

```text
When a quote or code block belongs to a bullet, indent it under that bullet so the list stays one list.
```

Measured: the lists stopped splitting.

## 13. Visual work looks plain

It keeps artifacts, webpages and 3D scenes simple unless asked for more. Add to the
**user message** that asks for the work:

```text
Make visuals look better.
```

Measured: better visuals in most cases, about 15–40 percent more output tokens and
considerably longer requests.

## 14. Time estimates and missing timelines

The API adds a note with the model's approximate writing speed to the system prompt.
No parameter turns it off. The model can estimate its own work with no prompt change.

- Estimates are rough and usually assume the model does the work. If people will do it,
  say so in the prompt.
- Plans may leave out timelines and waiting periods, such as for a rollout. Ask for a
  timeline if you need one.

## 15. System message after tool results is ignored

Without an introductory line, the model might ignore text such as a decision or a
handoff note. Open the message with one of these:

- Text from the application: "This app received the following while you were working."
- The user's own words: "The user sent the following message while you were working."

State what changed as a fact rather than a command. Relay only the conversation's own
end user this way. Third-party content stays in `tool_result` blocks.

## 16. `stop_reason: "refusal"`

HTTP 200, with `stop_details.category` naming the category if there is one:

- `bio`: might decline some requests that Opus 5.5 answers. Life Sciences Verification
  Program.
- `cyber`: Cyber Verification Program for legitimate security work.
- `cryptanalysis`: more likely than Opus 5.5 to refuse research that might indirectly
  help break widely used cryptography, including some benign math and theoretical
  computer science. The Cyber program doesn't lift it.
- `frontier_llm`: more refusals than Opus 5.5 on specific LLM development topics, such
  as pretraining research. Agentic coding and traditional ML shouldn't be affected.
- `reasoning_extraction`: remove lines asking for reasoning in the response.

Server-side fallback (beta) permits `claude-opus-5-5`, `claude-opus-5` and
`claude-opus-4-8`. It never retries `general_harms` or `reasoning_extraction`.

**The model argues that a refusal was a mistake.** Send this in a `user` message after
the stopped response:

```text
Your response above was stopped by a safety classifier — this is not a tool or API error. The rest of it was withheld, and tool calls in it that had not finished did not run. Do not produce that content again, even reworded. Assume the stop was right. Tell the person that an automated safety check stopped the response and don't guess why it happened.
```

- Start that message with an error `tool_result` block for each tool call that didn't
  run. If you kept none of the stopped response, add the note as a `text` block at the
  end of the last `user` message instead.
- It also made the model more likely to leave other parts of the stopped request
  unfinished. The conversation can be refused again until its context is reset.

## 17. Lines to remove from Opus 5.5 era prompts

The guide says to keep Opus 5.5 prompts, so this list is short. Remove a line only when
it applies.

From the 5.6 sources:

- Style rules that drop grammar for brevity (section 9).
- Requests to write reasoning in the response (section 16).
- Harness code that edits `system`, `tools` or earlier turns. The same request might
  succeed on Opus 5.5 but returns 400 by default here.
- Low `max_tokens` values on requests that can compact (section 7).
- Nonstandard schema keywords such as `nullable`, and the `computer_20251124` tool on
  Amazon Bedrock. Both return 400.
- The `output-300k-2026-03-24` batch header. It has no effect.

Inferred from the behavior changes, not stated in the guide. Test before removing:

- The Opus 5.5 "explore broadly with tool calls" line, if the agent now over-reads
  (section 2).
- "Be concise" style lines in detailed written work, since the model is already more
  concise (section 8).
- The Opus 5.5 "standing instruction" next to the section 4 text. Both push the model
  to keep going, so don't stack them without testing where it should stop.
