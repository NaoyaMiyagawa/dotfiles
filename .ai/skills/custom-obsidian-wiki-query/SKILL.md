---
name: custom-obsidian-wiki-query
description: Read-only Obsidian wiki lookup via `qmd`. Use when answering questions on project requirements, specs, business rules, flows, or architecture. Not for the LLM Wiki desktop app.
---

# Custom Obsidian Wiki Query

Implements the **query** workflow of the vault's LLM Wiki method. The vault's own
`CLAUDE.md` (`$OBSIDIAN_VAULT/CLAUDE.md`) is the schema — read it if you need the conventions.

## Scope

- Skip immediately if `$OBSIDIAN_VAULT` is unset (no Obsidian vault on this machine) and no `qmd` MCP `obsidian` collection is exposed.
- Use for domain / spec / architecture / codebase questions that a project wiki may already answer.
- Skip if the user wants a fresh code search unrelated to documented knowledge, or names the **LLM Wiki** app (outside this skill's scope).
- Read-only by default. Only write pages back when the user asks or confirms.

## Vault layout

- Root: `$OBSIDIAN_VAULT` — resolve it once (`echo "${OBSIDIAN_VAULT:?set OBSIDIAN_VAULT in your shell env}"`) and use that absolute path with Read/Grep, which don't expand env vars.
- Project wikis: `projects/<name>/wiki/` (one directory per project)
- Spine: `projects/<name>/index.md` (catalog), `log.md` (history); raw inputs in `sources/`
- The whole vault is indexed as the **qmd collection `obsidian`** (hybrid lexical + semantic search). qmd paths mirror vault-relative paths: `qmd://obsidian/projects/<name>/wiki/Auth.md` ⇄ `$OBSIDIAN_VAULT/projects/<name>/wiki/Auth.md`.
- Reading needs no setup — qmd/Grep/Read work directly. Writing a page back may require `/add-dir "$OBSIDIAN_VAULT"`.

## Search with qmd

Prefer the **`qmd` MCP server tools** (`query`, `get`, `multi_get` with `collections: ["obsidian"]`) when exposed in your session (e.g. Antigravity, where the standard sandbox blocks `mise` Node and paths outside the workspace). Otherwise use the local **qmd** CLI below (see `qmd skill show` for full query craft). Default to a structured hybrid query; author the fields yourself instead of pasting the user's raw sentence:

```bash
qmd query $'intent: <what to find, and the nearby-but-wrong concepts to avoid>\nlex: <exact page titles, entities, code symbols>\nvec: <the idea paraphrased in source-like wording>'
qmd query "..." -c obsidian        # scope to the vault collection when the index holds other collections too
qmd search '"exact phrase" title terms' -n 10   # BM25 only — faster when you know exact titles/symbols
```

Then pull full pages before answering — snippets are only leads:

```bash
qmd get "#f40328"                  # by docid (line-numbered, carries path + docid)
qmd multi-get "#f40328,#db3667" --format md
```

If a model-backed command fails (models/GPU unavailable), fall back to `qmd search`, then to Grep/Read over the resolved `$OBSIDIAN_VAULT` paths.

When the Obsidian app is running, `obsidian backlinks path=<vault-relative page>` lists the pages that link to a hit, which finds related pages that share no wording with the query. The `obsidian:obsidian-cli` skill has the syntax. Its `search` is lexical only, so qmd stays the primary search.

## Workflow

1. **Scope the project.** If the user names one, use it. Else infer from CWD (working in a repo named `foo` → `projects/foo`). Else search the whole collection.
2. **Find relevant pages.** Run `qmd query` (see above) with intent tuned to the project/topic. Skim the project `index.md` for the catalog when useful, then `qmd get`/`multi-get` the top hits for full content.
3. **Answer with citations.** Synthesize from the wiki content. Cite the pages used as `[[Page]]`, and pass through the repo paths / source pages those pages themselves cite. Distinguish documented fact from inference, and surface any relevant `> [!question] Open questions`.
4. **Handle gaps honestly.** If the wiki doesn't cover it, say so — do not fabricate. Offer to **ingest**: read the actual codebase/source (the repo you're working in) to answer now and, if useful, write a new page per the method.
5. **Optionally file back** (only on request/confirmation). Invoke `custom-obsidian-wiki-write`; it owns page creation, the index, the log, and re-indexing.
