# dotfiles

macOS dotfiles designed for an **AI-agent-first** workflow: AI coding agents (Claude Code, Codex, Antigravity/Gemini) run in a plain, non-blocking shell with zero aliases or plugins, while interactive human terminals get a lean zsh setup (`fzf`, `zhist`, `starship`, `mise`, Homebrew autosuggestions/syntax-highlighting).

## Repo layout

| Path | What it holds |
| --- | --- |
| `.ai/AGENTS.md` | Single source of truth for global agent rules, branching, skill triggers, review routing, and communication (loaded by Claude Code, Codex, and Antigravity/Gemini) |
| `.ai/skills/` | Shared agent skills (`custom-*` are tracked here; third-party skills are untracked symlinks) |
| `.ai/agents/`, `.ai/commands/`, `.ai/docs/` | Shared subagent definitions, custom commands, and reviewer/Codex routing docs |
| `.claude/` | Claude Code config (`CLAUDE.md`, `settings.json`, fast-path `hooks/`, `scheduled-tasks/`, `themes/`) |
| `.gemini/` | Antigravity/Gemini config (`GEMINI.md`, `config/skills.json`) |
| `.config/zsh/` | Split zsh config (`path.zsh`, `env.zsh`, `alias.zsh`, `function.zsh`, `prompt_theme.zsh`) |
| `.config/git/` | Global git config (`config`, `ignore`, `conf.d/alias.conf`, `conf.d/delta.conf`) |
| `.config/` | App configs (`zed`, `karabiner`, `mise`, `zhist`, `starship.toml`, `t3code/themes`, `phpantom_lsp`, `vscode/custom.css`, `launchd`) |
| `.githooks/` | Local `pre-commit` hook (privacy blocklist, shell/JSON syntax, and hook self-tests) |
| `bin/` | Helper scripts referenced by hooks (`ccstatusline-rounded`) |
| `Brewfile` | Curated Homebrew formulae and casks (`make brew`) |
| `Makefile` | Single-entry setup, explicit symlink manifest, and shell/hook tests |

## Shell architecture (Human vs. Agent)

- **`.zshenv`** (every shell): detects whether the shell is human (`_dotfiles_is_human`: interactive + TTY + no agent env markers like `CLAUDECODE`, `AI_AGENT`, `CODEX_*`, `ANTIGRAVITY_AGENT`, `CI`). Loads shared `PATH` (`path.zsh`) and non-secret env (`env.zsh`). Sets `EDITOR=true`, `GIT_EDITOR=true`, `PAGER=cat`, `GIT_PAGER=cat` for agents and non-TTY shells, and unsets them for human TTYs.
- **`.zprofile`** (login shells): re-sources `path.zsh` after macOS `path_helper` so Herd, `mise`, and Homebrew always beat `/usr/bin`.
- **`.zshrc`** (interactive shells): returns immediately if `! _dotfiles_is_human`. Human terminals load `function.zsh`, `alias.zsh`, byte-compiled cached shell inits (`fzf`, `zhist`, `direnv`, `starship`, auto-invalidated on binary upgrades), dynamic `mise activate zsh`, and Homebrew `zsh-autosuggestions` & `zsh-syntax-highlighting`.

## Setup on a new Mac

```bash
git clone https://github.com/NaoyaMiyagawa/dotfiles.git ~/dotfiles
make -C ~/dotfiles setup
```

`make setup` runs `install` (symlinks dotfiles, `~/.claude`, `~/.codex`, `~/.gemini`, `~/.t3/userdata/themes`, and enables `.githooks`), `brew` (`Brewfile`), and `mise install`.

Individual targets:
- `make install`: deploy all symlinks and activate repo git hooks
- `make brew`: install CLI tools, zsh plugins, `mise`, `zhist`, and Laravel Herd
- `make test`: verify zsh syntax, login/agent shell invariants, and Claude hook tests
- `make list`: show all managed symlinks
- `make clean`: remove managed symlinks from `~` (keeps repo and runtime data)
- `make help`: list all targets

## Machine-local untracked files

This repo is public. Keep employer names, work emails, and secrets in untracked local files:

| File | Purpose |
| --- | --- |
| `.git/private-terms.txt` | Optional local blocklist (one term per line) checked by `.githooks/pre-commit` to block accidental leaks |
| `.config/git/conf.d/work.conf` | Work `[user]` identity, included automatically for repos under `~/dev/work/` |
| `.config/zsh/secrets.local.zsh` | CLI tokens needed by both humans and agent CLIs (e.g., Jira, Sentry); the Jira token is not exported, only `bin/jira` passes it on |
| `.config/zsh/secrets.human.local.zsh` | Optional human-only secrets (never sourced in agent shells, denied in Claude `settings.json`) |
| `.claude/settings.local.json` | Machine- or work-specific Claude Code overrides |
| `.claude/scheduled-tasks/*/local.md` | Private repo/org lists referenced by tracked scheduled task skills |
