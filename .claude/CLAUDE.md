## Baseline
@~/dotfiles/.ai/AGENTS.md

## Long-running commands

- Run long commands (`codex exec`, test suites, builds) with `run_in_background: true`, do independent work, then end the turn. Foreground poll loops and `sleep` are denied; run condition waits with `run_in_background: true`. Check progress once with `tail -n 50 <file>`.

## Delegation

Keep design/architecture calls, context-dependent debugging, nuanced logic, small or medium edits cheaper to do than brief, and final verification **in-session**. Delegate isolated noisy or parallelizable work to cheaper subagents, and never ship a worker's result unread.

**Codex (mainly reviews):** Follow `~/dotfiles/.ai/docs/CODE-REVIEW.md` before any review and `~/dotfiles/.ai/docs/CODEX.md` before the first Codex run of a session; treat an empty `-o` file as a usage-limit error. It can also explore ideas or give a second perspective on a design (read-only, "Deep reasoning" row in `CODEX.md`). Never use it for codebase searches, triage, or unasked implementation.

**Claude workers (Sonnet default; at most two in parallel; delegate only when a large read/run returns a small result):**
- `verifier` (Sonnet, read/run-only): noisy test, build, or static-analysis verification; run quiet checks inline.
- `fast-worker` (Haiku for mechanical edits and review-gate style sweeps; pass `model: sonnet` for multi-rule code changes): well-specified execution.
- `connector-reader` (Haiku, read-only): long connector items; read short ones in-session (`fast-worker` and `verifier` have no MCP tools).

**Briefs stand alone** (no chat context): one task, paths, goal, constraints, and definition of done.

## rtk in auto mode

Exception to RTK.md: a hook prefixes `git`, `gh`, `ls`, `jq`, `wc`, `du`, `docker`, `make`, and package-manager commands with `rtk`, which auto mode refuses. Type the prefix yourself (e.g. `cd x && rtk git status`).

@~/.claude/RTK.md
