---
name: custom-obsidian-tasknotes
description: >-
  Use when creating, updating, backfilling, or checking Obsidian TaskNotes in
  the personal vault for tracked engineering work, T3 Code sessions, GitHub
  issues, or pull requests.
---

# Custom Obsidian TaskNotes

Maintain a live overview of tracked engineering work in the personal Obsidian vault using the **TaskNotes** format (`TaskNotes / Views / tasks-default`).

## Access Method

Skip TaskNotes entirely if `$OBSIDIAN_VAULT` is unset (no Obsidian vault on this machine) and no Obsidian MCP connector is exposed.

1. **Primary:** Use the official **Obsidian Connectors** MCP tools when available in the current session.
2. **Fallback (when sandboxed without Obsidian MCP):** Delegate a lightweight `claudeAgent` (`claude-haiku-5-5` or `claude-sonnet-5-5`) task to read and write files directly under `$OBSIDIAN_VAULT/tasks/items/`. Resolve `$OBSIDIAN_VAULT` once (`echo "${OBSIDIAN_VAULT:?set OBSIDIAN_VAULT in your shell env}"`).

## File and Naming Convention

- **Folder:** `$OBSIDIAN_VAULT/tasks/items/`
- **Filename:** `<repo> <issue-num> <short-slug>.md` (spaces, lowercase slug, e.g., `my-app 42 fix login retry.md`; omit `<issue-num>` for non-issue checklist notes such as `my-app v2 smoke test live features on real data.md`).

## Frontmatter Schema

Inspect an existing recent note in `tasks/items/` before creating the first note in a session so field names stay aligned. Standard frontmatter:

```yaml
---
type: task
status: queued # queued | in-progress | needs-you | done
priority: normal # low | normal | high
repo: <repo>
link: https://github.com/<owner>/<repo>/issues/<num>
pr: https://github.com/<owner>/<repo>/pull/<pr-num>
created: YYYY-MM-DD
updated: YYYY-MM-DD
tags:
  - task
---
```

### Field Rules

- **`status` lifecycle:**
  - `queued`: planned or parked follow-up not started yet.
  - `in-progress`: actively being designed or implemented.
  - `needs-you`: waiting on user mockup review, product decision, merge approval, or live real-data verification.
  - `done`: merged and settled.
- **`pr`:** Always a single URL string, never a YAML list. For multi-PR stacks, set `pr` to the closing or final PR URL and list the full stack in the note body and `## Log`.
- **`created` / `updated`:** `YYYY-MM-DD` (use actual merge dates when backfilling).
- **Body:** Concise summary plus a `## Log` section with dated bullets (`- YYYY-MM-DD: ...`).

## Workflow and Deduplication

1. **Search before creating:** Search `tasks/items/` by issue number and keywords first. If a note already exists for that issue, update its `status`, `pr`, `updated`, and append a `## Log` entry instead of creating a duplicate.
2. **Lifecycle updates:**
   - **On spawn:** Create or update the note to `status: in-progress` with `link`.
   - **On `needs_confirmation` or blocker:** Update to `status: needs-you` with a one-line summary of what is waiting.
   - **On merge and settle:** Update to `status: done`, set `pr` and `updated`, and log the merge.
3. **Public/private boundary:** Keep internal or real-data smoke-test notes inside Obsidian TaskNotes only; never copy private repo, org, or ticket names into public GitHub issues or PRs.
