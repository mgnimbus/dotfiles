# Phase {{N}} · {{TOPIC}}

Back to: [Progress](progress.md) · [Quiz](QUIZ-PHASE-{{N}}.md) · [Flashcards](FLASHCARDS.md#phase-{{N}}-{{topic-slug}})

**Goal:** {{ONE_SENTENCE_OUTCOME}} · **Domain:** {{DOMAIN}} ({{WEIGHT}}) · **Est.:** {{H}}h ({{SPLIT}}) · **Prereqs:** {{PREREQS}}

**Docs to know:** {{OFFICIAL_PAGES}}

## Objectives
- {{VERB}} {{OBSERVABLE_RESULT}}

## First principles

{{WHAT_IT_IS_AND_WHY_IT_EXISTS}}

## Mental model

{{TABLE_FLOW_OR_DIAGRAM_THE_LEARNER_CAN_REDRAW}}

<!-- exam-mode -->
## Speed pointers

```bash
{{GENERATOR_COMMANDS}}          # e.g. create-from-flags, then edit
```

Minimal skeleton (normally generated, not typed):

```yaml
{{SKELETON}}
```
<!-- /exam-mode -->

## Hands-on lab (~{{MIN}} min)

1. **{{STEP}}.**
   ```bash
   {{COMMANDS}}
   ```
   **Verify:** `{{CHECK_COMMAND}}` → expected: `{{EXPECTED_OUTPUT}}`

## Break/fix drills (~{{MIN}} min)

Inject the faults in random order, or use `lab/drills/`. Diagnose each one with the method: symptom → evidence (read-only first) → one hypothesis → test → smallest fix → verify. {{LADDER_LINK}}

| # | Inject | Symptom to recognise |
|---|---|---|
| B1 | {{INJECT}} | {{SYMPTOM}} |

<details><summary>B1 fix</summary>

{{ROOT_CAUSE}} → `{{FIX}}` → verify with `{{CHECK}}`.
</details>

## Traps that cost marks or outages
- ⚠️ {{COSTLY_TRAP}}
- {{TRAP}}

## Flashcards

[FLASHCARDS.md → Phase {{N}}](FLASHCARDS.md#phase-{{N}}-{{topic-slug}}) ({{COUNT}} cards). They recap this lesson section by section. Skim them daily.

## Done criteria
- [ ] Quiz ≥ {{PASS}}<!-- exam-mode -->, each ⏱ item under {{TARGET}} min<!-- /exam-mode -->
- [ ] Every lab step verified without notes
- [ ] All break/fix cases diagnosed with the method
- [ ] Challenge gate passed ([CHALLENGE-PHASE-{{N}}.md](CHALLENGE-PHASE-{{N}}.md), sealed: open it only when you sit it)
- [ ] Scores logged in [progress.md](progress.md)
