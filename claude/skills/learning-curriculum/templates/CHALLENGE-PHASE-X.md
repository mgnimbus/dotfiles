# Challenge gate · Phase {{N}}: {{TOPIC}}

> **Sealed.** Open this file only when you are ready to sit the gate. Don't open the key ([CHALLENGE-PHASE-{{N}}-KEY.md](CHALLENGE-PHASE-{{N}}-KEY.md)) until the time is up.

**Rules**
- Time limit: **{{TOTAL_MIN}} min** for everything. Start a timer. When it rings, stop: unfinished items score 0.
- Allowed: {{ALLOWED_RESOURCES}} only. No notes, no course files, no flashcards.
- Pass: **{{PASS}}/{{TOTAL}} (90%)**. An item counts only if its **Verify** command proves it.
- About 20% of items come from earlier phases ({{EARLIER_PHASES}}).{{FIRST_PHASE_NOTE}}
- Run top to bottom. Setup first, state-changing items last, cleanup at the end.

**Setup** (from the course folder, before the timer; run the scripts, don't read them):
```bash
bash challenge/{{N}}-setup.sh --i-am-on-a-disposable-lab   # sandbox + injected faults
bash --rcfile ~/.c{{N}}rc -i               # only if the setup created shell-state faults
```

---

**1.** ({{POINTS}} pt{{EARLIER_PHASE_TAG}}) {{SCENARIO_TASK}}
Verify: `{{VERIFY_COMMAND}}`

**2.** ({{POINTS}} pt) **Stacked faults:** {{SYMPTOM_THE_USER_SEES}}. There are {{K}} separate causes. Find and fix all of them.
Verify: `{{VERIFY_COMMAND}}`

---

**Stop.** Write down the time taken, then grade with the key.

**Cleanup:**
```bash
exit                                       # leave the challenge shell, if you opened one
bash challenge/{{N}}-reset.sh
```

**Score:** ___/{{TOTAL}} in ___ min → log it in progress.md (challenge log). If below {{PASS}}: work on the missed items, then ask for a variant (`-b`). Never retake these questions.
