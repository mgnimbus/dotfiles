# Quiz · Phase {{N}}: {{TOPIC}}

Back to: [Phase {{N}}](PHASE-{{N}}-{{TOPIC_SLUG}}.md) · [Progress](progress.md) · [Flashcards](FLASHCARDS.md)

Answer from memory, then open the answer. Pass mark: **{{PASS}}/{{TOTAL}}** (80%). Items marked 🧪 are checked on the lab, not just answered.<!-- exam-mode --> Items marked ⏱ are timed: target {{TARGET}} min each.<!-- /exam-mode -->

Each answer names the concept section it tests (e.g. "→ [Deployment](PHASE-{{N}}-{{TOPIC_SLUG}}.md#deployment)"), so a miss points straight at what to reread. Run the items top to bottom. Item 1 creates the sandbox, state-changing items come last, and the final line removes everything.

## Section A: Diagnose

**1.** {{SETUP_SANDBOX_AND_SCENARIO}}. It fails with `{{SYMPTOM}}`. What do you run first, and what result confirms your hypothesis?

<details><summary>Answer</summary>

`{{FIRST_COMMAND}}`. Confirmed when {{EVIDENCE}}. Why: {{REASONING}}.
</details>

## Section B: Build<!-- exam-mode --> (⏱)<!-- /exam-mode -->

**2.** 🧪<!-- exam-mode -->⏱<!-- /exam-mode --> In sandbox `{{SANDBOX}}`, {{TASK}}. Verify that {{OBSERVABLE}}.

<details><summary>Answer</summary>

```bash
{{COMMANDS}}
{{VERIFY_COMMAND}}     # expected: {{EXPECTED}}
```
Why: {{REASONING}}.
</details>

## Section C: Must-know facts

Use this section only for facts that cost marks or outages if forgotten.

**3.** {{QUESTION}}

<details><summary>Answer</summary>

{{ANSWER}}. Why it matters: {{CONSEQUENCE}}.
</details>

## Section D: State-changing (run last)

**4.** 🧪 {{STATE_CHANGING_TASK}}.

<details><summary>Answer</summary>

```bash
{{COMMANDS}}
```
Cleanup: `{{UNDO_COMMAND}}`
</details>

**Final cleanup:** `{{REMOVE_SANDBOX}}`

## Scoring

| Score | Action |
|---|---|
| ≥ {{PASS}} | Log it in progress.md, then sit the sealed challenge gate ([CHALLENGE-PHASE-{{N}}.md](challenge/CHALLENGE-PHASE-{{N}}.md)) before the next phase |
| {{PASS_MINUS_2}}–{{PASS_MINUS_1}} | Redo the missed items cold and timed, then retake them |
| < {{PASS_MINUS_2}} | Redo the lab and break/fix, then retake the quiz |
