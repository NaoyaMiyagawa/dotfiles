## Baseline

Follow the shared global agent rules in `~/dotfiles/.ai/AGENTS.md` (planning, branching, skills to invoke first, core principles, reasoning & communication, and CLI tool preferences) in addition to the Antigravity-specific rules below.

## Antigravity Sandbox & Runtimes

- **Obsidian / `qmd`**: Prefer the `qmd` MCP server (`query`, `get`, `multi_get` with `collections: ["obsidian"]`) over running `qmd` in `run_command`. The `qmd` CLI invokes `mise` Node under `~/.local/share/mise`, which the standard sandbox blocks.
- **`mise` runtimes (`node`, `npm`, `pnpm`, `npx`)**: Node is managed by `mise` under `~/.local/share/mise` (blocked in Standard Sandbox Mode). When a single command genuinely needs `node`, `npm`, `pnpm`, `vitest`, `tsc`, or `eslint`, run that command directly with `BypassSandbox: true` instead of burning a failed sandboxed turn on `node: not found`.

## Efficient Code Reading & Editing (Hybrid: CLI Batching + Native Tools)

- **Reading**:
  - For targeted lookups on known symbols, use `rg -n -C` first when a few context lines answer the question. When larger or multiple ranges are needed across files, locate line numbers with `rg -n` and extract all ranges in one `run_command` (`sed -n`), instead of chaining serial `read_file` turns.
  - For images/PDFs, cross-file bug investigation, or initial exploration (up to ~6 files), avoid keyhole `sed` loops. Grab full context in one turn via parallel `read_file`.
- **Editing**:
  - Keep native `edit_file` (using its `Edits` array for multiple hunks in one file) or `write_file` for single-file edits, 1-2 file localized changes, non-repetitive feature logic, and escape-heavy files (regex, shell scripts, templates).
  - For uniform symbol or text renames across many files, prefer a language-aware rename when available, or `rg -l 'Old' | xargs sd '\bOld\b' 'New'` (use `ast-grep` when `rg` hits comments or strings).
  - For repetitive structural edits across 3+ files with unique anchors, run one two-phase `python3 - <<'PY'` script that validates every match count in memory before writing anything, raises `ValueError` on mismatch (not `assert`), and preserves line endings (`newline=""`).
  - After any CLI batch edit, run `git diff --stat` and inspect the diff before reporting done.

### Reading Multiple Locations

```sh
sed -n '45,65p; 210,230p' apps/server/src/a.ts; echo '---'; sed -n '10,35p' apps/server/src/b.ts
```

### Mechanical Multi-File Editing (Two-Phase)

```sh
python3 - <<'PY'
edits = {
    "apps/server/src/a.ts": [
        ('import { Foo } from "./Foo.ts";\n', ""),
        ("  readonly foo: Foo;\n", ""),
    ],
    "apps/server/src/b.ts": [
        ("run(scope, foo)", "run(scope)"),
    ],
}

prepared = {}
for path, reps in edits.items():
    with open(path, "r", encoding="utf-8", newline="") as f:
        s = f.read()
    for old, new in reps:
        count = s.count(old)
        if count != 1:
            raise ValueError(f"{path}: expected 1 match, found {count} for {old[:80]!r}")
        s = s.replace(old, new, 1)
    prepared[path] = s

for path, content in prepared.items():
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(content)
PY
```
