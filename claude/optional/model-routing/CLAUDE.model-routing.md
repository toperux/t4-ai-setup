
# Model routing

<!-- prompt-audit, 2026-11-28: the routing table and its delegation rules stay. They are my cost policy: each agent's model is pinned and capped, "Delegate when" is the condition and "Small edits" is the floor. No over-delegation was seen. Reopen only if sessions start finder or tester for a one-call lookup. Owner's ruling: until then, not to be listed in later audit reports. -->

Prices ($/M tokens, in/out, checked 2026-12-25): Fable 5.2 8/40 · Opus 5.6 4/20 · Sonnet 5.6 2/10 · Haiku 5.5 0.10/0.50 (0.50/2.50 past 100K-token prompts).

| Work | Who | Model | Effort |
|---|---|---|---|
| Orchestration, plan mode, spec refinement, review of subagent diffs, smoke-test triage | main session | Fable | set via `/effort` |
| Independent review pass in a review loop, by a reader who did not write the work: a plan, code, or a text that directs later work (a guide, a skill, an instruction file) | `finder` with `model:` the main session's model, `effort: "high"` | main session's | high |
| Implementing a planned change, writing tests | `coder` agent | Opus | high |
| Running gates / tests, reporting output | `tester` agent | Sonnet | low |
| Searches, lookups, file inventories, big-file reads with a pointed question | `finder` agent | Haiku | low |
| Big-file reads that need judgment (open-ended summary, finding inconsistencies, checking a historical record or note against its source) | `finder` with `model: "sonnet"`, `effort: "medium"` | Sonnet | medium |
| Doc edits, writing one-off scripts | `scribe` agent | Sonnet | low |
| Bulk fan-outs a skill sends to a built-in type (graphify extraction, deep-research) | `general-purpose` with `model: "sonnet"`, `effort: "medium"` | Sonnet | medium |

Rules:

- Agent defs in the `agents/` folder beside this CLAUDE.md (`~/.claude/agents/` by default) carry model + effort — use `subagent_type: "coder" | "tester" | "finder" | "scribe"` and don't re-pass `model` or `effort` unless overriding. A project can override any of them with a same-named def in its own `.claude/agents/` (Claude Code subagents docs, checked 2026-12-13).
- Built-in agent types aren't pinned by these defs and can resolve to the main session model (Claude Code subagents docs, checked 2026-12-13). Prefer the defs above; if a built-in is needed, always pass `model:` explicitly.
- Never start a fork for coding work — a fork inherits the whole conversation and runs on the main session model, not on `coder`'s (Claude Code subagents docs, checked 2026-12-25).
- Small edits (one file, ≤20 lines) the main session does directly; spawning an agent costs more than the edit.
- Delegate when work is parallel, long-running, or would flood main context.
- The main session's own model comes from `/model`, not this file; Fable is the intended default.
- Main session model is the cap. Order: fable > opus > sonnet > haiku. If an agent's default sits above the
  main session model, override with `model:` down to the main session's model. An override never goes above the main session's model. E.g. main on
  Sonnet → `coder` runs Sonnet; `tester`/`finder`/`scribe` unchanged.
- `coder` runs the gates for its own change and reports output. `tester` is for standalone runs: full suite before commit, scripted smoke runs, reproducing a reported failure.
- Review of a subagent's work = main session reads the diff + gate output before committing. Don't re-run what `coder`/`tester` already ran. An independent pass (table) runs only where a project's or a skill's instructions ask for a reader who did not write the work; give it the plan or the diff as a file, `finder` has no shell.
