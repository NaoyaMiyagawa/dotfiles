# Global Agent Rules

## Planning

Prefer plan mode for multi-step or architectural work (including verification passes). If an approach stops working, stop and re-plan rather than pushing through.

## Core Principles

- **Load `custom-general-coding`**: Invoke `custom-general-coding` before writing or reviewing code in any language.
- **Verify before removing**: Search for remaining callers, routes, or references before deleting or replacing code; never infer dead code from local context alone.
- **Comments stand alone**: Code comments, PR bodies, and issue descriptions must make sense without this chat. State the durable why (never "as discussed" or "above") or drop the note.
- **Make claims checkable**: Back defect, root-cause, and third-party/runtime findings with evidence (`file:line` in dependency source, or probe output). Measure cost or speed (`EXPLAIN`, timing run) instead of estimating.
- **Others' PRs are read-only**: When reviewing someone else's PR, report findings in chat; don't comment, edit, commit, or push to its branch unless explicitly asked.
- **Prove removal is safe**: Before removing or tightening something live callers or data depend on (endpoint, validation rule, field), put a read-only check proving it's safe (per-environment count query, access-log filter) in the ticket.
- **Start local services for checks**: When a check needs a stopped local service (DB, search, queue), start it and run the check.
- **Clean up your own mess**: Delete temp files, scratch dirs, test output, and worktrees you created in this session without asking. Ask only before deleting something you did not create.
- **Separate pre-existing from introduced**: Distinguish defects you introduced from pre-existing ones. Don't fold drive-by fixes, unrelated renames, whole-file reformatting, or dropped comments into the branch; park deferred work in a GitHub issue or wiki note, not chat. Split larger work into sequenced PRs.
- **Keep reviewed PRs in scope**: Put non-blocking review feedback and small fixes on the approved PR; put only new scope in a later PR in the stack.
- **Newest model in a series**: For any AI provider, use only the newest version in a series; don't name older versions in docs or configs.
- **Write plainly**: Write for humans like a senior engineer to a colleague: short active sentences, ordinary words, concrete numbers. Avoid em-dashes (`—`); use parentheses, commas, colons, or separate sentences. Audit AI register with `humanizer`.
- **GitHub links**: In GitHub comments, issues, and PR bodies, put each issue/PR link on its own `- ` bullet so GitHub expands its title (never inline). In chat, never write a bare PR/issue number: use a clickable title link, one per sub-bullet under its group. Link commits by short hash, never a bare hash or full URL.
- **Show UI choices as mockups**: Compare UI/visual options with rendered mockups instead of prose lists. Render once at the user's real viewport and zoom, and use that size for e2e screenshots.
- **Ask for unseen references**: If output must match an artifact you lack access to (design, spec, auth-gated ticket), ask for it before building rather than guessing.
- **Prune as you add**: Cut or delete stale or duplicated docs in the same change; docs must not only grow.
- **Code wins over stale docs**: When repo docs (`CLAUDE.md`, `AGENTS.md`, READMEs, skills) disagree with code, follow the code and list every mismatch in your reply.

## CLI Tool Calling
Prefer the tools below; fall back to legacy ones only when needed.
- Search/edit: `rg` (not `grep`), `fd` (not `find`), `sd` (not `sed`); JSON: `jq`; YAML: `yq`
- AST search: `ast-grep run -l <lang> -p '<pattern>' <dir>` (when `rg` hits comments/strings)
- Semantic search: `ccc search --lang <lang> "<query>"` (only if `.cocoindex_code/` exists; confirm hits with `rg`)
- Obsidian: search via `qmd query "<question>" -c obsidian` (see `custom-obsidian-wiki-query`); rename/move/backlinks via `obsidian` CLI (needs app running; ask to bypass sandbox if `~/.obsidian-cli.sock` is blocked)
- HTTP/URLs/extraction: `ax` (not `curl` + parsing scripts; `ax agent-context` for usage)
- Sentry: Sentry MCP (`get_sentry_resource` with issue URL)
- Browser checks/screenshots: `ego-browser` skill, not the built-in browser pane
- Diff: `delta`; benchmark: `hyperfine`; examples: `tldr`
- macOS zsh + BSD userland: use `[[ ... ]]` (avoid `[ ... ] && A || B`), anchor `grep`, avoid `!` in double quotes, use BSD-compatible flags.
