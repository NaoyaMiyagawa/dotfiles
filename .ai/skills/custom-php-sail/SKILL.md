---
name: custom-php-sail
description: Run PHP/Laravel tooling (Pint linter, PHPStan static analysis, Deptrac, Pest/PHPUnit tests, and non-interactive Tinker), preferring native host PHP when possible and Sail when Docker services or extensions are required. Use when linting, analyzing, testing, or evaluating PHP snippets in a Laravel project.
---

# PHP / Laravel Tooling (Native First, Sail When Needed)

## Native vs. Sail

Prefer **native host PHP over Docker/Sail whenever possible** to avoid container overhead and keep parallel worktrees fast. Match the project's PHP minor version from `composer.json` (check `AGENTS.local.md` for a pinned `$PHP_BIN`, e.g., `/opt/homebrew/opt/php@8.4/bin/php` for `^8.4`, otherwise `php`).

- **Run natively on host PHP**: static tools that don't need Docker services or container-only extensions — **Pint**, **PHPStan**, **Deptrac**, and pure unit tests with no DB/service dependencies. Fall back to Sail only if a command fails on a missing host extension or container-only constant/runtime.
- **Run inside Sail (Docker)**: commands that need project services, container networking, or Docker-only extensions — **DB/integration Pest/PHPUnit tests**, **Tinker** hitting app services, and `composer` when host extensions don't satisfy `composer.json`.

When Sail is needed, confirm it is up (`./vendor/bin/sail ps`). If down, start only the services needed (check `docker-compose.yml` / `compose.yaml`, typically `app` + DB):
```bash
./vendor/bin/sail up -d app mysql
```
If `./vendor/bin/sail` is missing or Docker is down when Sail is required, stop and say so.

## Lint / format (Pint — native)

```bash
$PHP_BIN vendor/bin/pint -p --dirty              # modified files only
$PHP_BIN vendor/bin/pint -p {file/directory...}  # specific paths
```

## Static analysis (PHPStan / Deptrac — native first)

```bash
$PHP_BIN -d memory_limit=2G vendor/bin/phpstan analyze {filepath}  # after PHP changes
$PHP_BIN -d memory_limit=2G vendor/bin/phpstan analyze             # full app
$PHP_BIN -d memory_limit=2G vendor/bin/deptrac                     # architecture boundaries
```

Fall back to `./vendor/bin/sail exec app ./vendor/bin/phpstan analyze ...` only if host PHP fails on a missing extension or version mismatch.

## Tests (Pest / PHPUnit)

```bash
./vendor/bin/sail artisan test {filepath}  # DB/feature tests: pass changed test paths or --filter=
$PHP_BIN vendor/bin/pest {filepath}        # pure unit tests with no DB/service dependencies
```

- Do **not** pass `--parallel` locally on Sail (slower than single-process).
- For module-wide or full-repo runs, prefer committing, pushing, and letting sharded CI run it — only when committing/pushing is already part of the task.

## Tinker (one-off PHP evaluation — Sail)

Always pass `--execute` (never open an interactive REPL) and use `dump()` / `dd()` to surface values (bare expressions print nothing). Single-quote multi-line snippets so the shell doesn't expand PHP `$vars`:

```bash
./vendor/bin/sail artisan tinker --execute='dump(User::count());'
./vendor/bin/sail artisan tinker --execute='
$u = User::factory()->make();
dump($u->toArray());
'
```

Never run state-mutating code (writes, deletes, jobs, external calls) unless explicitly asked.
