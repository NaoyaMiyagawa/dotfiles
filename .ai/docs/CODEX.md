# Codex: local rules

Local rules for running Codex. They win over the `codex` skill where the two
disagree. The skill is third-party (`dzhng/skills`) and `npx skills update -g`
overwrites it, so local rules live here, not in the skill.

- Use for code and PR reviews only when `CODE-REVIEW.md` (same folder) routes the diff to Codex. That overrides the skill's "proactively review every substantive change". Outside reviews, use it only to explore ideas or get a second perspective on a design ("Deep reasoning" row). Keep general delegation on Claude Sonnet/Haiku.
- Pin model and effort per the table below; the skill says to leave both at their defaults.
- Done = process exited and the `-o` file is non-empty.

Run from the repo root: `cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"`.
Plain `codex exec "..."` inherits the `~/.codex/config.toml` defaults, and
those drift: the model and the effort both changed during 2026. For delegated runs
always pass an explicit model and effort so a config change can't silently turn a
routine task into a 30-minute run or an astra run. Tighten the prompt before
reaching for a bigger model. Pick per task:

| Task | Invocation |
|---|---|
| Code / cross review | `timeout 600 codex exec -p delegated --sandbox read-only review --base <branch> -m gpt-6.2-sol -c model_reasoning_effort=medium -o <file> < /dev/null` (branch diff) or `timeout 600 codex exec -p delegated --sandbox read-only -m gpt-6.2-sol -c model_reasoning_effort=medium -o <file> "..." < /dev/null` (custom prompt). `high` only for security-sensitive changes or large refactors. |
| Deep reasoning | `codex exec -p delegated --sandbox read-only -m gpt-6.2-sol -c model_reasoning_effort=high -o <file> "..." < /dev/null` |
| Mechanical execution | `codex exec -p delegated -m "$luna" -c model_reasoning_effort=low -o <file> "..." < /dev/null`; rerun on `gpt-6.2-sol` at `low` if luna struggles |
| Quick lookup / small Q&A | `codex exec -p delegated --sandbox read-only -m "$luna" -c model_reasoning_effort=low -o <file> "..." < /dev/null` |

Always redirect stdin from `/dev/null` (`< /dev/null`) or a prompt file (`- < prompt.txt`): an inherited open stdin wedges `codex exec` forever on `Reading additional input from stdin...`. In `codex exec review`, scope flags (`--base`, `--commit`, `--uncommitted`) and a positional prompt are mutually exclusive: use `review --base <branch>` with no prompt, or omit `review` when passing custom instructions.

The plan is ChatGPT Plus, with one weekly usage window. The model drives the
drain, not the effort: measured in 2026-12, astra used about 7 times the
weekly quota per input token that `gpt-6.2-sol` did (11M tokens on astra took 52%
of the week; 12M on sol took 8%), while reasoning tokens were under 0.1% of the
total at any effort. So:

- Never pass `-m gpt-6.3-astra`, or omit `-m`, unless the user asks for astra on that task.
- On astra, use only `low` or `medium` effort (`model_reasoning_effort`, or `reasoningEffort` in a T3 `delegate_task`). `medium` handles any task; higher efforts drain quota faster.
- On a usage-limit error, stop calling Codex and follow `CODE-REVIEW.md`. A retry cannot succeed before the reset time in the message.
- `model_not_in_accessible_catalog` ("not supported when using Codex with a ChatGPT account") means the `codex` binary is too old for that model, not that the account lacks it. Update the CLI (`pnpm add -g @openai/codex@latest`); don't switch to another model.

`-p delegated` loads `~/.codex/delegated.config.toml`, which turns off plugins and MCP servers not needed for disk-based reviews or exploration (drop `-p delegated` only if a Codex task explicitly needs a Codex plugin/MCP).

Luna is the cheapest series, so prefer it for routine work. Codex has no alias for
"latest luna", so resolve the newest one from the model list Codex caches on every run:

```sh
luna=$(jq -r '.models[].slug | select(test("^gpt-[0-9.]+-luna$"))' ~/.codex/models_cache.json | sort -V | tail -n 1)
```

Accepted `model_reasoning_effort` values: none, low, medium, high, xhigh, max. When a task
doesn't clearly fit a row, use `gpt-6.2-sol` at `medium`.

Reviews get a wall-clock budget: wrap them in `timeout 600` (Homebrew coreutils).
A review that hasn't exited in 10 minutes is rerun with a narrower scope or at
`low`, not waited on.
