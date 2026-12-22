---
description: "Self-review current branch PR diffs against Laravel/PHP coding standards (read skills, then audit diffs)"
---

PR self-review: verify every line you (or this session) changed matches the coding standards captured in the dotfiles skills below. **Read each listed file in full** before judging the diff.

## Mandatory: load standards for touched file types

Read only the files that apply to the diff's changed paths (get the changed file list first via `git diff --name-only <base>...HEAD`). Treat them as the source of truth—not memory or generic advice.

**All code**
- `~/dotfiles/.ai/skills/custom-general-coding/SKILL.md` (and `references/checklist.md` if doing the style pass in-session)

**Laravel production PHP (when non-test PHP files changed)**
- `~/dotfiles/.ai/skills/custom-laravel-coding/SKILL.md`
- `~/dotfiles/.ai/skills/custom-laravel-coding/references/checklist.md`
- Relevant sections of `~/dotfiles/.ai/skills/custom-laravel-coding/references/design.md` (only for kinds of code touched: models, resources, migrations, routes, jobs, etc.)

**Pest tests / factories (only when test or factory files changed)**
- `~/dotfiles/.ai/skills/custom-laravel-writing-tests/SKILL.md`
- `~/dotfiles/.ai/skills/custom-laravel-writing-tests/references/checklist.md`

**PHP tooling (when PHP files changed)**
- `~/dotfiles/.ai/skills/custom-php-sail/SKILL.md`

**Other applicable standards (only when touched)**
- React/TSX → `~/dotfiles/.ai/skills/custom-react-coding/SKILL.md` + `references/checklist.md`
- Shell scripts → `~/dotfiles/.ai/skills/custom-shell-scripting/SKILL.md`
- GitHub Actions → `~/dotfiles/.ai/skills/custom-github-actions-workflows/SKILL.md`
- Any other relevant `custom-*` coding skill — list it under Scope.

## Get the change set to review

1. **Base branch**: Prefer the PR’s merge base. Use `gh pr view --json baseRefName,headRefName` when a PR exists for the current branch; otherwise use `develop`, `main` or `master` as the repo default (ask once if ambiguous).
2. **Diff**: `git fetch` if needed, then `git diff <base>...HEAD` (three-dot) for commits on this branch, or `gh pr diff` for the open PR. Include renames and note new/deleted files.

Scope the review to **files touched in that diff**. If the user’s intent is “my changes only,” say so; otherwise review the full branch diff vs base.

## PHPStan (must be clean)

In the **application repository** (the repo whose PR you are reviewing), when PHP is in scope for that project and `phpstan` is available:

1. Follow `~/dotfiles/.ai/skills/custom-php-sail/SKILL.md` for **how** to invoke PHPStan (native host PHP first, Sail fallback when host extensions differ).
2. Run analysis on an appropriate scope for this change set (at minimum: all PHP files touched in the branch diff vs base; use the skill’s file-targeted command; run full-app analysis only when the user explicitly asks).
3. **Requirement**: PHPStan must complete with **no errors** (exit zero, no reported issues at the configured baseline/level). If it fails, treat that as **blocking**: overall summary is **fail**, list PHPStan findings first under **Findings**, and do not imply the branch passes review until those are resolved or you explicitly note why PHPStan could not be run (e.g. workspace is dotfiles-only, no `vendor`, or project does not use PHPStan).

## Self-review (your own work)

You are doing a **self-review**: assume you authored or applied these changes. Check:

- Conventions from the Laravel skill(s) (structure, naming, framework patterns, refactors).
- Test conventions from the Laravel testing skill **for any test/factory changes**.
- Formatting, static analysis, and test execution rules from `custom-php-sail` **where relevant**.
- **Scope creep on refactors**: if the PR title says `[REFACTOR]`, `chore:`, or `refactor:`, confirm no behavior changed. If a behavior delta is intentional, it belongs in a separate PR or must be called out explicitly in the description.

Flag **violations, risks, and gaps** (missing tests, silent edge cases, inconsistent patterns), not generic praise.

## Independent Codex review (different model, bias-free)

A self-review by the same model that wrote the code shares its blind spots. Get a **second opinion from Codex CLI** — a different model — for an unbiased, different-perspective pass. Do this *after* your own review, before presenting results.

- **Skip if** `~/dotfiles/.ai/docs/CODE-REVIEW.md` does not route this diff to Codex (rows 1 and 4), or Codex is rate-limited/unauthenticated or the CLI errors out; note that you couldn't get the second opinion and continue with your own findings.
- Give Codex a **self-contained, read-only** prompt: the base/head refs, how to get the diff, the standards files above, and "do not edit files."

```bash
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
timeout 600 codex exec -p delegated --sandbox read-only -m gpt-6.2-sol -c model_reasoning_effort=medium -o <scratchpad>/codex-review.md "Review the diff from \`git diff <base>...HEAD\` (or \`gh pr diff\`). Check bugs, edge cases, risks, and missing tests against these standards files: <exact list of loaded skill paths>. Flag violations with file:line and a concrete fix. Do not edit files." < /dev/null
```

Fold Codex's findings into the output: **attribute them** (e.g. "Codex flagged …") and reconcile disagreements with your own pass rather than blindly accepting or discarding them. You own correctness.

## Output format

1. **Scope**: base ref, head ref, and how the diff was obtained.
2. **PHPStan**: command(s) run, scope, pass/fail; if skipped, say why.
3. **Summary**: pass/fail with brief rationale (must be **fail** if PHPStan reported errors or exited non-zero when it was applicable to run).
4. **Findings**: ordered by severity (blocking / should-fix / nit). Each item: file path, approximate location if possible, what standard it breaks (cite the skill section or rule), and a concrete fix. Mark which findings came from the **Codex** second opinion vs your own review.
5. **Residual risk**: what you could not verify from the diff alone.

Do not apply fixes unless the user asks; this command is for review output first.
