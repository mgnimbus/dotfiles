# Phase {{N}} · {{TOPIC}}

Back to: [Progress](progress.md) · [Quiz](QUIZ-PHASE-{{N}}.md) · [Flashcards](FLASHCARDS.md#phase-{{N}}-{{topic-slug}})

**Goal:** {{ONE_SENTENCE_OUTCOME}} · **Domain:** {{DOMAIN}} ({{WEIGHT}}) · **Est.:** {{H}}h ({{SPLIT}}) · **Prereqs:** {{PREREQS}}

**Docs to know:** {{OFFICIAL_PAGES}}

**Lab-verified:** {{yes, DATE | not yet (offline checks: yq, schema, bash -n, DATE)}}

## Objectives
- {{VERB}} {{OBSERVABLE_RESULT}}

## Mental model

{{TABLE_FLOW_OR_DIAGRAM_THE_LEARNER_CAN_REDRAW}}

## {{OBJECT_OR_CONCEPT}}

- {{WHAT_IT_IS}}
- {{HOW_IT_BEHAVES}}
- {{THE_RULE_THAT_BITES}}

```yaml
{{MINIMAL_VALID_EXAMPLE}}          # only the fields that matter; comment the non-obvious ones
```

```bash
{{CREATE_IMPERATIVELY}}
{{GENERATE_TEMPLATE}} > {{FILE}}   # e.g. --dry-run=client -o yaml
{{APPLY}} -f {{FILE}}
{{INSPECT}}                        # get / describe / explain
{{CHANGE_OR_SCALE}}
{{DELETE}}
```

<!-- Repeat one "## {{OBJECT_OR_CONCEPT}}" section per object, component or technique.
     See CONCEPT-SECTION-EXAMPLES.md. Remove this comment. -->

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

[FLASHCARDS.md → Phase {{N}}](FLASHCARDS.md#phase-{{N}}-{{topic-slug}}) ({{COUNT}} cards). One card per concept section, in lesson order. Skim them daily.

## Done criteria
- [ ] Quiz ≥ {{PASS}}<!-- exam-mode -->, each ⏱ item under {{TARGET}} min<!-- /exam-mode -->
- [ ] Every lab step verified without notes
- [ ] All break/fix cases diagnosed with the method
- [ ] Challenge gate passed ([CHALLENGE-PHASE-{{N}}.md](CHALLENGE-PHASE-{{N}}.md), sealed: open it only when you sit it)
- [ ] Scores logged in [progress.md](progress.md)
