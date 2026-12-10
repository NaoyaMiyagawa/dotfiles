# Code review: which model reviews what

One source for reviewer choice. Other files point here; don't copy the table.

## Reviewers

| Reviewer | Use it for | Cost |
|---|---|---|
| Claude author read | The session that wrote the change reads its own diff. | None extra. |
| Claude fresh review | Requirements, design and cross-module impact, read without the author's context. One Claude Opus 5.5 subagent at medium effort, given the ticket or PR description (the intent), the diff, and read access to the repo, but not the author session's conversation. | Claude is the largest plan, so this is the default second opinion. |
| Codex | Bug hunting and deep tracing. `gpt-6.2-sol`, invoked per `CODEX.md`. | ChatGPT Plus, one weekly window. A review costs about 0.7% of it at `medium` or `high` (measured 2026-12: 34 runs at medium, 9 at high). The scarce one. |
| Gemini | Wording and intent of docs and specs only. Never business logic or cross-module impact. | Small plan, no measured record here. |

## Classifier

Classify from the diff. First match wins.

| # | The change is... | Reviewer | Effort |
|---|---|---|---|
| 1 | Docs, comments, formatting, renames, lockfiles, generated files, config values. Or the diff is unchanged since its last review. | None. Tooling only. | n/a |
| 2 | On a critical path, in any repo: auth or permissions, money, deleting or migrating data, concurrency (queues, locks, retries), crypto or signing, parsing input from outside the system, a public API contract. | Claude fresh review, then Codex. | Claude `medium`. Codex `high` for auth, crypto and outside input, `medium` for the rest. |
| 3 | One the user asked to have reviewed, or one you flag (below). | Codex. | `medium`; `high` if the user asks for a deep review. |
| 4 | In a personal repo (`gh repo view --json isInOrganization -q .isInOrganization` prints `false`; a repo with no GitHub remote counts as personal). | Claude author read. No second model. | Session effort. |
| 5 | Logic in a work repo. | Claude author read per commit. When the PR is ready for human review: one Claude fresh review, then one Codex pass. Not per commit. | Claude `medium`, Codex `medium`. |

Flag a change for row 3 when you could not run or test it, when you changed
logic you could not fully trace, or when it changes state shared across modules.
Say why you flagged it.

Gemini is an add-on, not a row. In a work repo, add one Gemini pass when the
diff changes 100 or more lines of docs or specs (not UI copy or translations),
including a docs-only diff from row 1. In a personal repo, only when the user
asks. Paste the diff into the prompt:

```sh
timeout 300 agy -p "<what to check>. Do not edit files. Diff: $(git diff <base>...HEAD -- <prose paths>)" --sandbox --output-format json < /dev/null | jq -r .response
```

## Rules for every second-model pass

- One pass per reviewer per diff state. Another pass needs a changed diff.
- Triage findings before acting. Fix what a normal flow can reach, and anything
  that loses data or weakens security. Report the rest as Low without fixing:
  Codex tends to rate rare edge cases as likely.
- On a Codex usage-limit error stop calling Codex. Row 3 falls back to a Claude
  fresh review. Rows 2 and 5 keep their Claude fresh review and skip the Codex
  pass. Say which pass was skipped.
