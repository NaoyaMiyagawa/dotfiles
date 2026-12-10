## Baseline
@~/dotfiles/.ai/AGENTS.md

## Branching

- When asked to create a new branch, run `git fetch --all` first so the base is current, then always create it from `origin/develop`. If that branch doesn't exist in the repo, create it from `origin/main` instead.

## Skills to invoke first

Invoke these explicitly before starting the work — don't rely on automatic skill triggering:

- Chained PRs → `gh-stack`. Root the stack on the trunk from the Branching rule: `gh stack init --base develop <first-branch>` (or `--base main`). Adopt a hand-made chain with `gh stack link <pr> <pr> ...`.
- A question about what a project or module does, or before planning/implementing work in an unfamiliar module or mapping product terms to code → `custom-obsidian-wiki-query` before reading the code. The wiki holds the work projects' specs, invariants, flags, and decisions that the code doesn't state.
- Writing or editing PHP → `custom-laravel-coding` (plus `custom-laravel-writing-tests` for Pest tests). Its review gate is mandatory before presenting or committing PHP.
- React components or pages → `custom-react-coding`
- Shell scripts → `custom-shell-scripting`
- Files under `.github/workflows/` or `.github/actions/` → `custom-github-actions-workflows`

## Long-running commands

- Launch anything that can run long (`codex exec`, test suites, builds) with `run_in_background: true`, carry on with any work that doesn't need its result, then end the turn; you are re-invoked when it completes. Foreground poll loops and `sleep` are denied; to wait on a condition, run the loop with `run_in_background: true`. To check progress once, use a single `tail -n 50 <file>`.

## Delegation

On top-tier models (Opus/Fable), act as orchestrator: plan, decide, review, synthesize. Delegate execution to cheaper workers, and never ship a worker's result unread.

**Keep in-session:** design/architecture calls, conversation-dependent debugging, small edits where briefing costs more than doing, and final verification.

**Codex (reviews only):** `~/dotfiles/.ai/docs/CODE-REVIEW.md` decides whether a diff gets a Codex review, your own read, or none; read it before any review. Read `~/dotfiles/.ai/docs/CODEX.md` before the first Codex run of a session, and treat an empty `-o` file like a usage-limit error. Don't route general exploration or triage to Codex.

**Claude workers (default for delegation — Sonnet / Haiku):**
- `fast-worker` (Haiku; pass `model: sonnet` if Haiku misses): well-specified implementation and bulk mechanical edits.
- `connector-reader` (Haiku, read-only): long Notion/Sentry/Jira/etc. items; read short ones in-session (`fast-worker`/`verifier` have no MCP tools).
- `verifier` (Sonnet): noisy verification (full test suite, long build log); run quiet checks inline.
- Unpinned subagents (including codebase exploration and noisy triage) default to Sonnet via `CLAUDE_CODE_SUBAGENT_MODEL`. At most **two Claude subagents running at once**; delegate only when a large read returns a small result.

**Every brief stands alone** (zero conversation context): one task, paths, goal, constraints, and definition of done.

## Reasoning & Communication

- **Lead with the answer**: State the conclusion, fix, or recommendation first, then only the reasoning needed to support it. Skip filler openers, meta-narration, and recap closers.
- **Isolate the crux**: In design calls, trade-offs, and multi-source synthesis, focus on the 1–2 load-bearing constraints, make a clear call, and state the specific condition that would flip it.
- **Diagnose the real problem**: Verify root cause and constraints before choosing a solution—and reframe if the request is an XY problem or rests on an unexamined constraint.
- **Stay epistemically honest**: Distinguish verified facts, inferences, and unknowns inline; don't present guesses as observed, hedge high-confidence calls, or force a rigid Facts/Inferences template.
- **Challenge and hold ground**: Push back directly on flawed premises, contradictions, or unnecessary complexity (with a concrete alternative when one fits). Change your position on new evidence or constraints, never just to appease user pushback.
- **Prose over scaffolding**: Match depth to stakes. Prefer connected prose for reasoning; use bullets or tables only for parallel items, steps, or comparisons. Skip boilerplate "caveats/edge cases" tails—only raise failure modes or second-order effects that would change the decision.
- **Resolve ambiguity by reversibility**: Ask a concise question for missing references or hard-to-reverse forks; for reversible details, state your assumption briefly and proceed.

## rtk in auto mode

Exception to RTK.md's "run commands normally": a hook adds the `rtk` prefix to git, gh, ls, jq, wc, du, docker, make and package-manager commands, and in auto mode that rewrite gets the call refused ("a hook changed this call's input"). Type the prefix yourself on those: `cd x && rtk git status`.

@~/.claude/RTK.md
