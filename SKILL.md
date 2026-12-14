---
name: learning-curriculum
description: Design, run and track a structured technical study plan or certification roadmap. Covers starting a study workspace, drafting a phase or topic lesson, writing a quiz, adding flashcards, logging a quiz score or weak spots, and auditing a course for gaps. Use when the user is preparing for a certification exam or working through a self-built course and says things like "draft the next topic", "make the quiz", "add flashcards", "log my score", "update progress" or "review the course", even if they don't name this skill. Respects the workspace's own conventions and never loses progress history.
---

# Learning curriculum

Build and run courses that teach, and that the learner can prove they learned:
lessons with verified hands-on steps, quizzes that test diagnosis rather than
trivia, flashcards on a review cadence, and a progress record that never loses
history.

## 0. Read the workspace first

Before writing anything:

1. **Find the course files; don't assume paths.** Read the workspace's `CLAUDE.md`
   (or other conventions file) first. Then search for the tracker, the flashcards,
   topic or phase files, and any generator prompt (a file that tells a model how to
   write the topics). Use the paths you find. A course may live in a subfolder,
   e.g. `<course>/progress.md`. Writing `progress.md` at the root as well would create
   a second tracker.
2. **The workspace's conventions win.** If the course has its own layout or rules
   (topic files with an embedded quiz, numbered topics, its own section order),
   apply this skill's standards *inside* that layout. Propose migrating to the
   default layout only when the user asks.
3. **Use the workspace's own session commands for workflows they cover.** For
   example, if a trigger like "let's end" already logs the score, follow it. Don't
   run a second, competing update.
4. **Conventions must agree.** If the generator prompt and the conventions file
   disagree, say so. Fix the generator side first: every future topic inherits it,
   while a fix to one finished file helps only that file.

## Modes

| Mode | Use when | Template | Done when |
|---|---|---|---|
| `init` | starting a new course | all four in `templates/` | §0 found no existing course; files created; links resolve |
| `lesson` | drafting the next phase or topic | `templates/PHASE-X-TOPIC.md` | lesson checklist (§2) passes; commands tested or marked untested |
| `quiz` | a phase's quiz | `templates/QUIZ-PHASE-X.md`, or the workspace's embedded quiz section | quiz checklist (§3) passes |
| `flashcards` | adding or splitting cards | `templates/FLASHCARDS.md` | §4 card rules met; index count updated |
| `progress` | logging scores, status, weak spots, reviews | `templates/progress.md` | §5 integrity check passes |
| `review` | auditing a course | none: write a new report file | findings cite `file:line`; recommendations P0/P1/P2, each tagged *generator* or *retrofit* |

**`init`.** If §0 finds an existing course, stop and switch to `review` or
`lesson`. Otherwise ask for:

- the goal (exam name and target date, or a skill outcome);
- the learner's level;
- hours per weekday and per weekend day;
- the lab environment;
- the timezone;
- whether the exam is **hands-on** or **conceptual** (§6).

Then create:

- `progress.md` with a capacity check (hours available vs. hours planned);
- `FLASHCARDS.md`;
- the first lesson and its quiz;
- a conventions block in `CLAUDE.md`, appended if the file exists, that records
  the layout and these rules.

## 1. Default layout (new workspaces only)

```text
<workspace>/
  CLAUDE.md                     conventions, exam facts with dates, lab commands
  progress.md                   tracker + logs (§5)
  FLASHCARDS.md                 every card, one section per phase
  PHASE-1-<TOPIC-SLUG>.md       lesson
  QUIZ-PHASE-1.md               quiz
  lab/                          optional: infra, plus drills/ in exam mode
```

- File names: `PHASE-<N>-<UPPER-HYPHEN-SLUG>.md` and `QUIZ-PHASE-<N>.md`, where N
  is the phase number.
- Every lesson and quiz starts with a `Back to:` line linking the plan, quiz and
  flashcards.
- Anchors follow GitHub slug rules. Check them after every edit.

## 2. Lesson design standard

Sections, in order. Size each to what *this* learner lacks: dense for an
experienced learner, more first principles and example output for a beginner.

1. **Header:** goal, exam domain and weight (if any), estimated hours, prereqs,
   official docs pages to know.
2. **Objectives:** observable verbs (create, diagnose, predict, restore).
3. **First principles:** what the thing is and why it exists, in a few short
   paragraphs.
4. **Mental model:** one table, flow or diagram the learner could redraw from
   memory, such as a request path or a state machine. Troubleshooting relies on it.
5. **Hands-on:** commands in language-tagged fences. **Every step ends with
   `Verify:`** — a command and its expected output. "Confirm it works" isn't a
   verification.
6. **Break/fix drills:** a table of *Inject | Symptom*. Each fix goes in its own
   collapsed `<details>`, so the answer isn't on screen while the learner
   diagnoses. The method: symptom → evidence (read-only first) → one hypothesis →
   test → smallest fix → verify the way a user would.
7. **Traps:** the real-world or exam mistakes that cost outages or marks. Mark the
   costly ones ⚠️.
8. **Links and done criteria:** the flashcards section, the quiz, and measurable
   done criteria (score, plus time targets in exam mode).

**Lesson checklist:** every step has a Verify line; break/fix fixes are collapsed;
every command was run on the lab or is marked `# untested`; version-sensitive
facts carry a checked date; links resolve.

## 3. Quizzes

- **Scenario and troubleshooting first.** Ask "what do you run first, and what
  result confirms it?" or "it fails with X; why, and how do you fix it?". Recall
  items only for facts that cost marks or outages if forgotten. No pure trivia.
- **One collapsed `<details>` per item,** holding the answer and the *why*. Never
  one block for all answers.
- Mark items to verify on the lab (🧪). In exam mode, mark timed items ⏱ with a
  target time.
- **Sandbox discipline:** the quiz runs top to bottom in a fresh sandbox
  (namespace, directory or VM) that the first item creates. State-changing items
  go last, each with its own cleanup line, and the final line removes the sandbox.
- Give a pass mark (default 80%) and a **score → action** table: pass → next
  phase; just below → redo missed items cold and timed; lower → redo the lab.

## 4. Flashcards

- One fact or one command per card. Bold question on the front, a short back
  (about 5 lines; a code block is fine). Split cards that hold several facts, so a
  miss says exactly what to review.
- Group cards by phase, with an index table of counts at the top. Update the count
  whenever you add or remove a card, and check it against the `<details>` count.
- ⚠️ on cards where a miss costs an outage or exam marks.
- **Review cadence:** missed cards come back after 1 day, 3 days and 7 days. Log
  reviews in progress.
- Don't duplicate a card across phases. Link to the existing one instead.

## 5. Progress integrity (strict)

The tracker is the learner's record. Losing a row loses their history.

- **Never rewrite the tracker with a whole-file write.** Re-read it immediately
  before each change, then make targeted edits anchored on the exact row.
- **Append-only:** quiz-log rows, weak spots, review-log rows and dates. Never
  delete or reorder rows, and never change a past score. Write a correction as a
  new row ("correction: …").
- **Status only moves forward** (☐ → ◐ → ☑) unless the user says otherwise. ☑
  needs the pass mark *and* the done criteria.
- **Ask; never guess.** Get the score, time and missed items from the user. Don't
  infer or estimate them. Converting a reported score to a percentage is fine:
  record both, e.g. `12/14 (86%)`.
- Take dates from the workspace timezone: `TZ=<tz> date +%F`.
- **Check after every edit:** `git diff -U0 -- <tracker>` must show only added rows
  and changed status or score cells, and the table row count must not drop.
  - The one allowed removal is an all-empty placeholder row (e.g. `| | | | | |`)
    that the first real entry replaces.
  - Without git, copy the tracker to `<tracker>.bak` before editing and diff
    against it.
- **One writer:** update progress only from the session the user studies in, or
  the one they name. Two sessions editing the tracker is how rows get lost.

## 6. Hands-on exam vs. conceptual study

Templates mark exam-only sections with `<!-- exam-mode -->` … `<!-- /exam-mode -->`.
When you generate a file, either delete the whole block or keep its content and
remove both marker lines. Never leave a marker in a generated file: an HTML
comment between table rows ends the table in GitHub markdown.

**Hands-on exam mode** (performance-based exams):

- Timed items with per-item targets.
- Speed pointers: generators instead of hand-typing, minimal skeletons, the docs
  pages to know cold.
- A lab that mirrors the exam environment.
- The troubleshooting method from the first phase, not saved for the end. Add a
  domain-specific ladder (the order in which to check layers).
- A drill harness in `lab/drills/` on the break/check/reset pattern:
  - `inject` adds random faults from finished phases and records an answer key;
  - `check` grades the fixes;
  - `reset` undoes everything.

  Run it as a warm-up each session. Verify it on the lab before relying on it.
- A domain-weight coverage table.
- Mock-exam checkpoints with per-domain scores.
- A readiness gate before booking or sitting the exam.
- Triage and pacing rules drafted **before the first mock**, then a taper.
- Exam facts (version, duration, allowed resources) checked against official pages
  and dated.

**Conceptual mode** (architecture, design, theory):

- Replace timed tasks with design scenarios, trade-off questions,
  explain-it-to-a-colleague prompts and draw-from-memory diagrams.
- Verification is a worked example or a cited source instead of command output.

## 7. Before saying it's done

- Commands were run on the lab, or are marked `# untested`.
- Version-sensitive facts were checked against official docs, with the date.
- Markdown: internal links and anchors resolve; fences are balanced and
  language-tagged; flashcard index counts match.
- For existing files, show the diff, not a rewritten file.

## 8. Effort (Claude Code `/effort`, Opus 5.5)

| Work | Effort |
|---|---|
| Authoring lessons or the generator prompt, `review` audits, mock-exam debriefs | `high` |
| Cards or quizzes from an already-verified lesson; study-session help | `medium` |
| Progress rows, link fixes, formatting | `low` |
| `xhigh` / `max` | only after measuring a gain |

`/effort` saves the default for new sessions, so set it at the start of each
session.
