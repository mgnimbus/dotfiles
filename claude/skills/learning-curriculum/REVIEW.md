# Review: learning-curriculum skill

Reviewed 2026-12-22 against the CKA course (evidence) and linux101 (reference; sampled: the plan, the first part of the phase 5 guide, its quiz and some of its cards, the capstone scripts). `cka/challenge/` and `linux101/key/` were not opened.

- **Line numbers** in the skill refer to commit `4618db2`, before the fixes. `CLAUDE.md`, `k8s_basics.md` and `cka/` are in `/home/nimbus/kubernets_basics/`.
- **Tags:** *skill* is fixed in this folder; *workspace* is fixed in a course (phase 3).
- **Ranks:** P0 loses history, exposes sealed content or breaks a course. P1: a fresh session would probably get something wrong or leave something out. P2: worth improving.

| ID | Rank | Tag | Finding | Status |
|---|---|---|---|---|
| S1 | P0 | skill | Nothing keeps sealed files out of searches and audits | fixed |
| S2 | P1 | skill | The skill's own rules make chapters thin | fixed |
| W1 | P1 | workspace | The CKA rules cap chapter depth and override S2 | open |
| W2 | P1 | workspace | Chapters 01 and 02 are below the wanted depth | open |
| W7 | P1 | workspace | `cka/02` teaches an `envFrom` rule that looks wrong | open |
| S3 | P1 | skill | "Draft the next topic" can end with only the lesson | fixed |
| S4 | P1 | skill | Fault scripts are required but have no template | fixed |
| S5 | P1 | skill | The troubleshooting ladder has no shape or home | fixed |
| S6 | P1 | skill | The exam playbook is undescribed and scheduled too late | fixed |
| S7 | P1 | skill | The tracker check passes when git isn't tracking the file | fixed |
| S8 | P1 | skill | The feedback step can't be done as written | fixed |
| S9 | P2 | skill | The effort table is for Opus 5.5 | fixed |
| S10 | P2 | skill | Small mismatches between SKILL.md and the templates | open |
| W3 | P2 | workspace | 00 has no break/fix or edge-cases section | open |
| W4 | P2 | workspace | Kubernetes ladder, drills and playbook not built | open |
| W5 | P2 | workspace | 01 and 02 say the gate is written later | open |
| W6 | P2 | workspace | Quizzes have no score → action table | open |

## P0

### S1 · skill · Nothing keeps sealed files out of searches and audits
- **Evidence:** `SKILL.md:23-28` says to search the course, `:53` to audit it with `file:line` quotes, `:297-301` to run checks on course files. None excludes the challenge. `:174-178` seals the challenge and key but not the setup script, which holds the faults. `:82` puts challenge files next to the lessons.
- **What goes wrong:** a `review` session, or one recursive grep, can show you the test before you sit it.
- **Fix:** a sealed-files rule in §0 covering challenge, key, scripts and drill answer keys, with search and git exclusions. The default layout uses `challenge/`.

## P1

### S2 · skill · The skill's own rules make chapters thin
- **What the detailed files do that 01 and 02 don't:** open with the problem an object solves (`k8s_basics.md:308-318`); give each variant or use its own example (`:321-403`, `:1136-1247`); say what the example produces (`:1126`, `:1248`) and what failure looks like (`:353`, `:405`); put expected output beside commands and add a fix table and tested examples (`cka/00-terminal-speed.md:47-64`, `:107-123`).
- **Contrast:** ConfigMap takes about 235 lines in `k8s_basics.md:1034-1271` and 30 in `cka/02-app-config.md:106-135`. One bullet there (`:109`) lists the three ways in. A pod using it appears only in the combined `full` pod (`:406-408`, `:446-449`).
- **The benchmark is uneven:** its Pod and Probes sections (`:40-62`, `:104-145`) are short, and `cka/02-app-config.md:198-238` covers probes better. So the rule has to say what detail means as well as name files.
- **Rules that cap depth:** `SKILL.md:15-17`, `:104`, `:117-118`, `:124-129`, `:145-146`; `templates/PHASE-X-TOPIC.md:18-35`; `templates/CONCEPT-SECTION-EXAMPLES.md:3` and both examples.
- **What goes wrong:** a session that follows every rule still writes a chapter you have to supplement from the docs.
- **Fix:** a depth rule and a new concept-section spec in §2, no bullet cap, benchmark files named by the workspace, a matching lesson template, and deeper worked examples. Cards stay one per `##` section.
- **Also fixed:** the old systemd example (`CONCEPT-SECTION-EXAMPLES.md:66`) had a comment after `Restart=on-failure`. `systemd-analyze verify` shows systemd ignores that line.

### W1 · workspace · The CKA rules cap chapter depth and override S2
- **Evidence:** `CLAUDE.md:34` and `cka/PROMPT.md:40-45` ask for 3–5 bullets and one manifest, while calling `k8s_basics.md` the benchmark.
- **What goes wrong:** workspace rules win over the skill, so new CKA topics stay thin until these change.
- **Fix:** use the S2 structure and name both benchmark files. Change `PROMPT.md` first, then `CLAUDE.md`.

### W2 · workspace · Chapters 01 and 02 are below the wanted depth
- **Evidence:** the S2 contrast. In 01, for example, the Deployment section (`cka/01-architecture-core-objects.md:191-231`) doesn't say what a healthy result looks like or show how a rollout fails.
- **What goes wrong:** you study from two files instead of one.
- **Fix:** after W1, deepen them, starting with ConfigMap and environment variables in 02. Re-estimate the hours: about 83h are planned against 87h available (`cka/progress.md:35`, `:68`).

### W7 · workspace · `cka/02` teaches an `envFrom` rule that looks wrong
- **Evidence:** `cka/02-app-config.md:72`, `:520` and `cka/FLASHCARDS.md:434` say `envFrom` skips keys such as `app.conf`. The Kubernetes `RelaxedEnvironmentVariableValidation` feature gate, which allows almost all printable ASCII characters in variable names, has been stable and locked on since v1.34. The course targets v1.37. (Read 2026-12-22 from the kubernetes/website source; not tested on the lab.)
- **What goes wrong:** you learn a wrong fact and repeat it daily from the card. Added after the plan was approved.
- **Fix:** import a ConfigMap with an `app.conf` key through `envFrom` on the lab, then correct all three places.

### S3 · skill · "Draft the next topic" can end with only the lesson
- **Evidence:** the `lesson` row (`SKILL.md:48`) names one template and one checklist, but `:174-175` wants the challenge written in the same session, and `templates/PHASE-X-TOPIC.md:3`, `:67` and `:73` link to a quiz, cards and challenge.
- **What goes wrong:** dead links, and a gate that is written late or never.
- **Fix:** `lesson` covers all four parts unless the user asks for the lesson alone.

### S4 · skill · Fault scripts are required but have no template
- **Evidence:** `SKILL.md:179-183` and `:271-276` describe setup/reset and inject/check/reset scripts. The layout (`:75-84`), the mode table (`:50`) and `templates/` have none.
- **What goes wrong:** each session invents its own, probably without the capstone's safeguards: a disposable-host flag (`linux101/capstone/break-server.sh:23`), no second run (`:32`), a check that rejects lazy fixes (`check-server.sh:28-33`).
- **Fix:** `templates/FAULT-SCRIPTS.md`, linked from §3b, §6 and the mode table.

### S5 · skill · The troubleshooting ladder has no shape or home
- **Evidence:** `SKILL.md:269-270` gives it one sentence, and `{{LADDER_LINK}}` (`templates/PHASE-X-TOPIC.md:50`) points to a file nothing creates.
- **What goes wrong:** the ladder is skipped, or looks different in every lesson.
- **Fix:** `TROUBLESHOOTING.md` in the layout and in `init`, with its columns and order defined in §6.

### S6 · skill · The exam playbook is undescribed and scheduled too late
- **Evidence:** `SKILL.md:280` says to draft it before the first mock; `templates/progress.md:19-21` lists it after mock #2. Its contents aren't described.
- **What goes wrong:** the first mock is taken without pacing rules, which wastes one of the few attempts.
- **Fix:** §6 lists the contents. The tracker row moves above mock #1, and the taper gets its own row.

### S7 · skill · The tracker check passes when git isn't tracking the file
- **Evidence:** `SKILL.md:247-252` relies on `git diff` and uses a `.bak` copy only "without git". For an untracked file `git diff` prints nothing (tested).
- **What goes wrong:** in a course fresh from `init`, a lost row passes the check.
- **Fix:** use the `.bak` route whenever `git ls-files --error-unmatch` fails.

### S8 · skill · The feedback step can't be done as written
- **Evidence:** `SKILL.md:333-334` and `FEEDBACK.md:3` want a commit's own hash inside that commit, in "this skill's git repo". The skill now lives in dotfiles.
- **What goes wrong:** the hash is missing or wrong, and a plain commit can pick up unrelated work.
- **Fix:** `done YYYY-MM-DD`, with the add and commit limited to this folder.

## P2

### S9 · skill · The effort table is for Opus 5.5
- **Evidence:** `SKILL.md:304-314`. Both 5.6 models default to `medium`, and a level doesn't mean the same amount of thinking as on 5.5 (`prompt-designer/references/opus-5-6-patterns.md`, `sonnet-5-6-patterns.md`, section 1). Claude Code saves the level per model, and `s` in the slider applies it to one session (code.claude.com/docs/en/model-config, checked 2026-12-22).
- **What goes wrong:** a one-off `low` becomes that model's default for your next writing session.
- **Fix:** a table for Opus 5.6 and Sonnet 5.6, and the correct saving rule. The level per task is a judgment, not published guidance.

### S10 · skill · Small mismatches
- **Evidence:**
  - `SKILL.md:88` wants a link to "the plan"; the templates link Progress, and there is no plan file.
  - `SKILL.md:238` says "review-log"; `templates/progress.md:62` has a "Flashcard skim log".
  - `templates/QUIZ-PHASE-X.md:7` promises a section link in each answer; its sample answers have none.
  - `SKILL.md:259-260` covers markers on their own lines; the quiz and lesson templates also use inline ones.
  - The tracker template has no challenge column, though ☑ depends on the gate.
  - Conceptual mode wants a rubric (`SKILL.md:201`); the key template has none.
- **What goes wrong:** small differences between courses, unlikely to cause a wrong result.
- **Fix:** align the wording and add the column, the links and a rubric block.

### W3 · workspace · 00 has no break/fix or edge-cases section
- **Evidence:** `CLAUDE.md:33` requires both; `cka/00-terminal-speed.md` goes from Lab (`:324`) to Quiz (`:339`).
- **What goes wrong:** the file you use as a benchmark breaks the course's own layout.
- **Fix:** add the sections, or exempt 00 in `CLAUDE.md`.

### W4 · workspace · Kubernetes ladder, drills and playbook not built
- **Evidence:** `cka/BACKLOG.md:7-9` are open, and the playbook row (`cka/progress.md:34`) comes after both killer.sh attempts (`:30`, `:33`).
- **What goes wrong:** you'd reach killer.sh #1 without them.
- **Fix:** build them from the S4–S6 additions and move the row.

### W5 · workspace · 01 and 02 say the gate is written later
- **Evidence:** `cka/01-architecture-core-objects.md:508` and `cka/02-app-config.md:685` say "written before you start it"; `CLAUDE.md:32` says it's written with the topic. Not checked whether those gates exist.
- **What goes wrong:** you could finish a topic and find no gate.
- **Fix:** confirm the files exist, then correct the wording.

### W6 · workspace · Quizzes have no score → action table
- **Evidence:** `cka/00-terminal-speed.md:341`, `cka/01-architecture-core-objects.md:376`, `cka/02-app-config.md:528` and `cka/PROMPT.md:46-48` give only a pass mark.
- **What goes wrong:** after a near miss you have to decide what to redo.
- **Fix:** add the table (already in `cka/BACKLOG.md:11`).

## Result per check

1. **Agreement:** pass marks and done criteria agree. Mismatches: S3, S6, S10.
2. **Two-layer style:** a session can reproduce the lesson, quiz and card shapes. Gaps: S1, S3, S4, S7. CKA's embedded quizzes and numbered files are deliberate, so they aren't findings.
3. **Chapter depth:** S2 in the skill, W1 and W2 in the course.
4. **Backlog gaps:** ladder S5, drill harness S4, playbook S6. The score → action table is already in `SKILL.md:166-168` and `templates/QUIZ-PHASE-X.md:56-62`.
5. **Model references:** S9. Sonnet 5.6 suits link fixes and formatting, and cards or quizzes from a verified lesson. The other effort mentions are fine.
6. **Advisor:** nothing in the skill or the course relies on it, and no step assumes a second model checks the work.
