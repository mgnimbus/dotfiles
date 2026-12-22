# Challenge key · Phase {{N}}: {{TOPIC}}

> Open only after the time is up. Grade strictly: an item scores only if its verify output matches.

## 1. {{SHORT_TITLE}}

```bash
{{SOLUTION_COMMANDS}}
{{VERIFY_COMMAND}}      # expected: {{EXPECTED_OUTPUT}}
```
Why: {{REASONING}}. Common miss: {{TRAP}}.

## 2. Stacked faults

| Fault | Evidence that reveals it | Fix |
|---|---|---|
| {{FAULT_1}} | `{{COMMAND}}` shows {{OUTPUT}} | `{{FIX}}` |

Expected final state: `{{VERIFY_COMMAND}}` → `{{EXPECTED}}`.
