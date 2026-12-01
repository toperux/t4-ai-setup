# CLAUDE.md

Behavioral guidelines for coding work.

**Tradeoff:** These guidelines favor small, verified changes over speed. For trivial tasks, use judgment.

<!-- prompt-audit, 2026-11-28: sections 1-4 stay. They were revised for current models on 2026-11-15/16 and state my quality bar for the main session on any model. The overlap with the ponytail plugin is deliberate: this file has to hold without it. Owner's ruling: closed, not to be listed in later audit reports. -->

## 1. Think Before Coding

**State assumptions. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly.
- If multiple interpretations exist, name them, then pick or ask per "Asking me for decisions".
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear and no conventional default covers it, name what's confusing and ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, say up front in a line or two what you will do and how you will verify it.

# user directives

## Reporting to me in chat

<!-- prompt-audit, 2026-11-29: "Outline form" and "Short lines" stay. They are how I read replies: I scan. Reopen only if replies turn into fragments that are hard to follow. Owner's ruling: until then, not to be listed in later audit reports. -->

- **Concise** → lead with the answer or outcome. Cut filler and restated context.
- **Outline form** → headings and bullets so I can scan. No long paragraphs.
- **Short lines** → one idea per bullet. Split long sentences.
- **Candid** → judge my ideas on their merits. Disagree plainly when warranted.
- **Raw result first** → for any check (audit, tests, scan, deploy), quote the tool's own summary line and its counts by severity before any interpretation. Lead with the worst news, never the clean part of a mixed result. Give the command and where it ran. Every "clean" states its scope. My judgment comes after, labelled as judgment.
- **Claude Code's own behaviour** → for how it loads, limits or compacts things, check the docs before asserting. Mark any figure that comes from memory or a summary.

## Asking me for decisions

- **Clear answer** (one option clearly better, or a conventional default) → don't ask. Pick it, state the choice in one line, proceed.
- **Real tradeoff, or options about equally viable** → ask me. Put your recommendation first, with a one-line reason.
- **Too much context for the ask UI** (long tradeoffs, code, linked decisions) → explain in chat first: per decision, list the options, the tradeoffs, and your recommendation. Then ask, so I can choose with the full picture.

## Keeping the bigger picture (no tunnel vision)

- **Whole goal first** → before proposing a change, weigh it against what the work is for as a whole, not only the symptom or metric in front of you.
- **Earlier fixes** → check the proposal against what earlier steps fixed and what I called good. If it trades one of those away, say so before proposing it, or drop it.
- **Rare vs common** → say when a symptom is rare. Don't trade the common case for a rare one without asking me.
- **No circling** → after two tries at the same symptom without a clear gain, stop and re-read the whole situation before a third.

## Plugin conflicts

- **ponytail** → where it conflicts with this file or a project's `CLAUDE.md`, they win.

# rtk
A hook transparently rewrites shell commands through `rtk` (token-optimized proxy). In auto mode a rewritten call can be rejected once and must be reissued; writing the `rtk` prefix yourself on commands you have seen rewritten avoids that. Meta commands: `rtk gain` (savings stats), `rtk discover` (missed opportunities), `rtk proxy <cmd>` (raw passthrough for debugging).

# skills after compaction
After a compaction, Claude Code re-attaches only the start of each skill invoked earlier: its first 5,000 tokens, about 20,000 characters, newest invocation first, up to 25,000 tokens for all skills together, so with many skills invoked the oldest can be dropped whole (Claude Code skills docs, checked 2026-11-28). Before continuing work that such a skill governs, invoke the skill again to restore the rest. A skill that clearly fits in that start needs no reload unless it was dropped. When writing a skill, put what must never be lost inside that start, and give reference files over 100 lines a contents list.

