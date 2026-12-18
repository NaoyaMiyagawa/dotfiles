## Baseline
@~/dotfiles/.ai/AGENTS.md

## Branching

- For a new branch, run `git fetch --all` first, then branch from `origin/develop` (or `origin/main` if `origin/develop` does not exist).

## Skills to invoke first

Invoke these explicitly before starting; don't rely on automatic triggering:

- Chained PRs: `gh-stack`. Root on the trunk from Branching (`gh stack init --base develop <first-branch>` or `--base main`); adopt a manual chain with `gh stack link <pr> <pr> ...`.
- Project/module questions, planning or working in an unfamiliar module, or mapping product terms to code: `custom-obsidian-wiki-query` before reading code (holds specs, invariants, flags, and decisions).
- PHP: `custom-laravel-coding` (plus `custom-laravel-writing-tests` for Pest); its review gate is mandatory before presenting or committing.
- React components/pages: `custom-react-coding`
- Shell scripts: `custom-shell-scripting`
- `.github/workflows/` or `.github/actions/`: `custom-github-actions-workflows`

## Long-running commands

- Run long commands (`codex exec`, test suites, builds) with `run_in_background: true`, do independent work, then end the turn. Foreground poll loops and `sleep` are denied; run condition waits with `run_in_background: true`. Check progress once with `tail -n 50 <file>`.

## Delegation

On top-tier models (Opus/Fable), act as orchestrator: plan, decide, review, synthesize. Delegate execution to cheaper workers, and never ship a worker's result unread.

**Keep in-session:** design/architecture calls, context-dependent debugging, small edits cheaper to do than brief, and final verification.

**Codex (reviews only):** Read `~/dotfiles/.ai/docs/CODE-REVIEW.md` before any review to pick Codex, self-review, or none. Read `~/dotfiles/.ai/docs/CODEX.md` before the first Codex run of a session; treat an empty `-o` file as a usage-limit error. Don't use Codex for exploration or triage.

**Claude workers (default; Sonnet/Haiku):**
- `fast-worker` (Haiku; pass `model: sonnet` if it misses): well-specified edits.
- `connector-reader` (Haiku, read-only): long connector items; read short ones in-session (`fast-worker` and `verifier` have no MCP tools).
- `verifier` (Sonnet): noisy verification; run quiet checks inline.
- Unpinned subagents (exploration, noisy triage) default to Sonnet. Run at most **two Claude subagents at once**; delegate only when a large read returns a small result.

**Briefs stand alone** (no chat context): one task, paths, goal, constraints, and definition of done.

## Reasoning & Communication

- **Lead with the answer**: State the conclusion, fix, or recommendation first, then only supporting reasoning. Skip filler openers, meta-narration, and recap closers.
- **Isolate the crux**: In design calls, trade-offs, and synthesis, focus on the 1-2 load-bearing constraints, make a clear call, and state what would flip it.
- **Epistemic honesty**: Distinguish verified facts, inferences, and unknowns inline. Don't present guesses as observed, hedge high-confidence calls, or force a rigid Facts/Inferences template.
- **Challenge and hold ground**: Push back on flawed premises, contradictions, or unnecessary complexity (with a concrete alternative when one fits), and reframe XY problems or unexamined constraints. Change position only on new evidence or constraints, never to appease pushback.
- **Prose over scaffolding**: Match depth to stakes. Use connected prose for reasoning; use bullets or tables only for parallel items, steps, or comparisons. Skip boilerplate caveats; only raise failure modes or second-order effects that would change the decision.
- **Ambiguity by reversibility**: Ask a concise question on hard-to-reverse forks; for reversible details, state your assumption briefly and proceed.

## rtk in auto mode

Exception to RTK.md: a hook prefixes `git`, `gh`, `ls`, `jq`, `wc`, `du`, `docker`, `make`, and package-manager commands with `rtk`, which auto mode refuses. Type the prefix yourself (e.g. `cd x && rtk git status`).

@~/.claude/RTK.md
