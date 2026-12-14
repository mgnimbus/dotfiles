---
name: learning-curriculum
description: Design, run and track a structured technical study plan or certification roadmap. Covers starting a study workspace, drafting a phase or topic lesson, writing a quiz, adding flashcards, logging a quiz score or weak spots, and auditing a course for gaps. Use when the user is preparing for a certification exam or working through a self-built course and says things like "draft the next topic", "make the quiz", "add flashcards", "log my score", "update progress" or "review the course", even if they don't name this skill. Respects the workspace's own conventions and never loses progress history.
---

# Learning curriculum

Build and run courses that teach, and that the learner can prove they learned:
lessons with verified hands-on steps, quizzes that test diagnosis rather than
trivia, flashcards on a review cadence, and a progress record that never loses
history.

**Two layers.** The *macro* layer is the course skeleton: phases, quizzes, a
consolidated flashcards file, a sealed challenge gate and an append-safe tracker
(§1, §3–§5). The *micro* layer is how each lesson is written: a run of dense
**concept sections**, each with bullets, then one minimal declarative example,
then a progressive CLI block (§2). No filler prose in either layer.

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
5. **Running sessions don't see convention changes.** A conventions file is read
   when a session starts, so after you edit one, tell the user to have any
   running session reread it.

## Modes

| Mode | Use when | Template | Done when |
|---|---|---|---|
| `init` | starting a new course | all in `templates/` | §0 found no existing course; files created; links resolve |
| `lesson` | drafting the next phase or topic | `templates/PHASE-X-TOPIC.md` | lesson checklist (§2) passes; commands tested or marked untested |
| `quiz` | a phase's quiz | `templates/QUIZ-PHASE-X.md`, or the workspace's embedded quiz section | quiz checklist (§3) passes |
| `challenge` | writing a topic's gate, or grading an attempt | `templates/CHALLENGE-PHASE-X.md` + `templates/CHALLENGE-PHASE-X-KEY.md` | §3b rules met; item counts of challenge and key match |
| `flashcards` | writing or rewriting a topic's recap cards | `templates/FLASHCARDS.md` | §4 card rules met; index count updated |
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
- the first lesson, its quiz and its sealed challenge (§3b);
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
  CHALLENGE-PHASE-1.md          sealed gate (§3b), plus CHALLENGE-PHASE-1-KEY.md
  lab/                          optional: infra, plus drills/ in exam mode
```

- File names: `PHASE-<N>-<UPPER-HYPHEN-SLUG>.md` and `QUIZ-PHASE-<N>.md`, where N
  is the phase number.
- Every lesson and quiz starts with a `Back to:` line linking the plan, quiz and
  flashcards.
- Anchors follow GitHub slug rules. Check them after every edit.

## 2. Lesson design standard

### Outer skeleton (macro), in order

1. **Header:** a back-to line, goal, exam domain and weight (if any), estimated
   hours, prereqs, official docs pages to know, and a **Lab-verified** line
   (`yes, <date>` or `not yet (offline checks: …, <date>)`).
2. **Objectives:** observable verbs (create, diagnose, predict, restore).
3. **Mental model:** one table, flow or diagram the learner could redraw from
   memory, such as a request path or a state machine. Required when the topic
   is a system or a flow; optional when it is a set of objects.
4. **Concept sections:** one per object, component or technique (spec below).
   They replace separate "first principles" prose and a separate command dump.
5. **Hands-on lab:** numbered steps that combine the concepts. **Every step
   ends with `Verify:`**, a command and its expected output. "Confirm it works"
   isn't a verification.
6. **Break/fix drills:** a table of *Inject | Symptom*. Each fix goes in its own
   collapsed `<details>`, so the answer isn't on screen while the learner
   diagnoses. The method: symptom → evidence (read-only first) → one hypothesis →
   test → smallest fix → verify the way a user would.
7. **Traps:** the real-world or exam mistakes that cost outages or marks. Mark the
   costly ones ⚠️.
8. **Flashcards link, quiz, done criteria:** measurable criteria (score, time
   targets in exam mode, challenge gate passed).

Size the bullets to what *this* learner lacks, but never pad: an experienced
learner gets the same structure with fewer, sharper bullets.

### Concept section (micro)

Each `## <Object or concept>` section has these parts, in this order:

1. **3–5 bullets:** what it is, how it behaves, and the one rule that bites.
   Facts only: no intro sentence, no history, no "in this section".
2. **One minimal declarative example** (manifest, config file, unit file):
   - valid as written, block style, consistent 2-space indentation;
   - only the fields that matter; a short `#` comment on any non-obvious field;
   - left out when the concept has no declarative form.
3. **A progressive CLI block**, in this order, skipping steps that don't exist
   for the concept:
   create imperatively → generate a template (`--dry-run`-style) → save to a
   file → edit → apply → inspect → change/scale → delete.
   - A short inline `# comment` on any line that isn't obvious.
   - Every command passes its scope explicitly (namespace, host, profile), per
     the workspace's rules.
   - Placeholders are named in a comment, never left bare.
4. *Optional:* a field table (field | where | notes) when three or more fields
   are easy to confuse.

Worked examples, including one outside Kubernetes:
[templates/CONCEPT-SECTION-EXAMPLES.md](templates/CONCEPT-SECTION-EXAMPLES.md).

**Lesson checklist:**
- every concept section has bullets and a CLI block, plus an example where the
  concept has a declarative form;
- every lab step has a Verify line; break/fix fixes are collapsed;
- every YAML/config block parses, and complete objects pass schema validation
  where the domain has a schema (e.g. `kubeconform -strict`);
- `bash -n` passes on every bash block;
- commands were run on the lab, or are marked untested (§7);
- version-sensitive facts carry a checked date; links resolve.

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
- Give a pass mark (default 80%) and a **score → action** table: pass → take the
  challenge gate (§3b); just below → redo missed items cold and timed; lower →
  redo the lab.

## 3b. Challenge gate (before the next phase)

A harder, stricter test of a finished phase. Passing it is what makes the phase ☑.

- **Sealed.** Write it in the authoring session at the same time as the lesson,
  not on demand in the study session. Put the answer key in a **separate file**
  so it can't be opened by accident. The learner doesn't open the challenge until
  they sit it. Other sessions don't open it until the gate starts, and don't open
  the key until time is up; put that rule in the workspace's conventions.
- **Faults live in scripts, not in the challenge text.** Put fault injection and
  undo in `<N>-setup.sh` and `<N>-reset.sh`, which the learner runs without
  reading. A child script can't change the learner's interactive shell, so
  shell-state faults (aliases, completion, exports) go in an rcfile the learner
  opens with `bash --rcfile <file> -i`.
- **The learner may be watching the authoring session.** Warn them before the
  tool calls that write the challenge. Verify the files with counts only, and
  report paths, rules and start steps, never item content.
- **No new material.** Use harder combinations of this phase's skills, plus about
  20% of items from earlier phases. Skip that share for the first phase and say so
  in the file.
- **Diagnosis-heavy.** Items are scenario or troubleshooting tasks. At least one
  task stacks 2–3 faults that must all be found.
- **Strict defaults** (the workspace may override them):
  - pass at 90%;
  - one total time limit (exam mode: the sum of per-item targets at exam pace;
    stop when the time is up);
  - only the resources allowed in the real exam;
  - an answer counts only when the learner's verify command proves it.
- Sandbox, per-item cleanup and a final cleanup as in §3.
- **On a fail:** log the misses in the challenge log, work on the weak spots, then
  have a writing session write a variant (`…-b`). Never retake the same questions.
- **Conceptual mode:** written scenarios, timed, graded against a rubric in the
  key file.

## 4. Flashcards: topic recap, read daily

Cards are for **recall, not testing.** When the learner needs a topic again, its
cards give a glimpse of what the lesson discussed, and they read them every day.
The quiz and the challenge gate do the testing.

- **One card per concept section, in lesson order.** The first card is "<topic>
  at a glance": the mental model in about 5 lines.
- **Front:** the section as a cue, e.g. "Config into a pod: the 3 ways, and which
  ones update live".
- **Back, about 6–14 lines,** in the concept section's own shape:
  1. 1–2 bullets: what it is and how it behaves;
  2. the minimal example or its key fields;
  3. 3–6 key commands from the section's CLI block;
  4. the ⚠️ gotcha;
  5. a link to the lesson section for the full detail.
- Take content only from the lesson body. A card adds no new facts and never
  uses quiz or challenge answers, which would give the test away.
- Keep `<details>`, so the learner can try to recall first or just read. Number
  the cards so they can be referred to.
- Group cards by phase, with an index table of counts. Update the count whenever
  you change cards, and check it against the `<details>` count.
- ⚠️ on cards whose content costs an outage or exam marks.
- **Cadence:** skim the current and previous phase's cards daily, and all cards
  weekly.
- Scenarios, timed tasks and trick questions go in the quiz or the challenge, not
  in cards.

## 5. Progress integrity (strict)

The tracker is the learner's record. Losing a row loses their history.

- **Never rewrite the tracker with a whole-file write.** Re-read it immediately
  before each change, then make targeted edits anchored on the exact row.
- **Append-only:** quiz-log and challenge-log rows, weak spots, review-log rows and dates. Never
  delete or reorder rows, and never change a past score. Write a correction as a
  new row ("correction: …").
- **Status only moves forward** (☐ → ◐ → ☑) unless the user says otherwise. ☑
  needs the quiz pass mark, the done criteria *and* a passed challenge gate (§3b).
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
- CLI blocks lead with generators instead of hand-typing; minimal skeletons;
  the docs pages to know cold.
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

- Commands were run on the lab, or are marked untested: per command with
  `# untested`, or for a whole file with the header line
  `Lab-verified: not yet (offline checks: …, <date>)`. Clear it once the
  learner runs the lab.
- Version-sensitive facts were checked against official docs, with the date.
- Offline checks: every YAML/config block parses (`yq`); complete objects pass
  schema validation; `bash -n` passes on every bash block; generator commands
  run client-side where they can.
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

## 9. Improving this skill

The skill improves from what the learner notices while studying. Capture notes
in one place and apply them in another.

- **Notes go in `FEEDBACK.md`,** next to this file. Entries are append-only, one
  line each: `- YYYY-MM-DD · <workspace>/<topic> · <observation> · open`
- **Study session:** when the user says "skill note: …", or the workspace's
  end-of-session trigger asks for notes, append the line. Never edit `SKILL.md`
  or the templates from a study session.
- **Writing session** (`/effort high`): when the user says "process skill
  feedback", take each `open` note in turn:
  - if it applies to any course, change `SKILL.md` or the templates;
  - if it applies only to this course, change that workspace's conventions file
    or generator prompt instead;
  - otherwise reject it.

  Then change its status to `done <short-hash>` or `rejected: <reason>`, show the
  diff, and commit in this skill's git repo, one commit per batch.

