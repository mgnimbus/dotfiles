# API settings that shape prompts, by model

These settings decide which prompt lines are still needed. Values were verified
on 2026-12-14 (5.6 columns: 2026-12-22) against each model's "What's new" and migration pages. They change
between releases, so check
`https://platform.claude.com/docs/en/models/<model>/whats-new-<model>` before
giving a user a value you would bet on. "Check" means the sources read for this
skill did not state it.

| | Opus 5.6 | Sonnet 5.6 | Opus 5.5 | Sonnet 5.5 | Haiku 5.5 | Fable 5.2 |
| --- | --- | --- | --- | --- | --- | --- |
| Model ID | `claude-opus-5-6` | `claude-sonnet-5-6` | `claude-opus-5-5` | `claude-sonnet-5-5` | `claude-haiku-5-5` | `claude-fable-5-2` |
| Default effort | `medium` | `medium` | `medium` | `high` (API) | `medium` | `high` |
| Thinking | always on (adaptive) | always on (adaptive) | always on (adaptive) | on by default | on by default | always on (adaptive); thinks even when told not to at `medium`+ |
| Turn thinking down/off | lower effort only; `disabled`, `between_tools` → 400 | `low` effort, then the "minimal thinking" text; `disabled`, `between_tools` → 400 | lower effort only; `disabled` → 400 | `between_tools` at low–high; `disabled` → 400 | `disabled` at low–high | lower effort only; `disabled` → 400 |
| `budget_tokens` | 400 | 400 | 400 | 400 | 400 | 400 |
| `tool_choice` any/tool | 400; use `auto` + `strict: true` | 400; use `auto` + `strict: true` | 400; use `auto` + `strict: true` | 400; use `auto` + strict | accepted | 400; use `auto` + `strict: true` |
| Sampling params | omit (can 400) | omit (400) | omit | check | omit (can 400) | check |
| Assistant prefill | 400 | 400 | 400 | 400 | 400 | 400 (all 4.6+ models) |
| `thinking.display` default | `omitted` | `omitted` | `omitted` | `omitted` | `omitted` | `omitted` |
| Text between tool calls | `text` blocks; progress-update thinking blocks if longer than a sentence or two | progress-update thinking blocks if longer | progress-update thinking blocks | thinking blocks if longer than a sentence or two | — | progress-update thinking blocks |
| Max output | 128k | 128k | 128k | 128k | 128k | 128k (1M context) |
| Computer use | `computer_toolset_20260801` (`computer_20251124` → 400) | `computer_toolset_20260801` (`computer_20251124` → 400) | `computer_toolset_20260801` | `computer_toolset_20260801` | `computer_toolset_20260801` (`computer_20251124` → 400 except Bedrock) |
| Server-side fallback | beta; permits Opus 5.5, Opus 5, Opus 4.8; skips `reasoning_extraction`, `general_harms` | beta; permits Sonnet 5.5, Sonnet 5; skips `reasoning_extraction`, `general_harms` | beta; skips `reasoning_extraction` | beta; retries only `cyber`, `frontier_llm` on Sonnet 5 | none | beta (`fallbacks: "default"`); skips `reasoning_extraction` |

## Rules that apply to every row

- Thinking counts toward `max_tokens`, so leave room for it.
- Read content blocks by `type`. A response may start with an empty `thinking` block.
- Changing top-level `effort` between requests invalidates the cache. Per-message
  effort (beta) keeps the cache and needs adaptive thinking.
- Thinking blocks are tied to the model and the conversation. Keep history
  append-only. Editing `system` or `tools` mid-session, or rewriting earlier turns,
  invalidates them (400, or dropped blocks with
  `thinking.block_binding.prefix_mismatch_behavior: "drop_block"`). On Opus 5.6 and
  Sonnet 5.6 the 400 is the default, even for requests that succeeded on 5.5.
- Prompt-side consequence: per-turn reminders must be **appended** (turn-scoped
  system message, `clear_at: "next_user_message"`, header
  `mid-conversation-system-clear-at-2026-08-21`), never inserted and later deleted.
- Progress-update text needs `display: "updates"` (header
  `thinking-display-updates-2026-08-18`) to be visible.

## Changes that apply to Opus 5.6 and Sonnet 5.6 only

- Structured outputs and strict tools can end with `stop_reason:
  "schema_enforcement_failed"` (Amazon Bedrock returns an error instead). Check the stop
  reason before parsing. Most nonstandard schema keywords, such as `nullable`, return 400.
- With `display: "summarized"`, each summary arrives after the reasoning ends instead of
  streaming. Show progress another way and raise idle timeouts.
- Context editing gives no warning before it clears old tool results.
- Reasoning carries from Sonnet 5.6 to Opus 5.6, but not from Opus 5.6 to any other
  model. Keep sending the full history when a conversation switches models.
