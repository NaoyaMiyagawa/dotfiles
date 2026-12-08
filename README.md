# dotfiles

macOS dotfiles designed for an **AI-agent-first** workflow: AI coding agents (Claude Code, Codex, Antigravity/Gemini) run in a plain, non-blocking shell with zero aliases or plugins, while interactive human terminals get a lean zsh setup (`fzf`, `starship`, Homebrew autosuggestions/syntax-highlighting).

## Repo layout

| Path | What it holds |
| --- | --- |
| `.ai/AGENTS.md` | Single source of truth for global agent rules (loaded by Claude Code, Codex, and Antigravity/Gemini) |
| `.ai/skills/` | Shared agent skills (`custom-*` are tracked here; third-party skills are untracked symlinks) |
| `.ai/agents/`, `.ai/commands/`, `.ai/docs/` | Shared subagent definitions, custom commands, and agent reference docs |
| `.claude/` | Claude Code config (`CLAUDE.md`, `settings.json`, `hooks/`, `scheduled-tasks/`, `themes/`) |
| `.gemini/` | Antigravity/Gemini config (`GEMINI.md`, `config/skills`) |
| `.config/zsh/` | Split zsh config (`path.zsh`, `env.zsh`, `alias.zsh`, `function.zsh`, `prompt_theme.zsh`) |
| `.config/git/` | Global git config (`config`, `ignore`, `conf.d/alias.conf`, `conf.d/delta.conf`) |
| `.config/` | App configs (`cmux`, `zed`, `karabiner`, `lazygit`, `starship.toml`, `t3code/themes`, `phpantom_lsp`) |
| `bin/` | Helper scripts referenced by hooks and launchd agents (`ccstatusline-rounded`, `cmux-pr-titles`) |
| `Brewfile` | Curated Homebrew formulae and casks (`make brew`) |
| `Makefile` | Symlink deployment and setup targets |

## Shell architecture (Human vs. Agent)

- **`.zshenv`** (every shell): detects whether the shell is human (`_dotfiles_is_human`: interactive + TTY + no agent env markers like `CLAUDECODE`, `AI_AGENT`, `CODEX_*`, `ANTIGRAVITY_AGENT`, `CI`). Loads shared `PATH` (`path.zsh`) and non-secret env (`env.zsh`). Sets `EDITOR=true`, `GIT_EDITOR=true`, `PAGER=cat`, `GIT_PAGER=cat` for agents and non-TTY shells.
- **`.zshrc`** (interactive shells): returns immediately if `! _dotfiles_is_human`. Human terminals load `function.zsh`, `alias.zsh`, `fzf --zsh` (`Ctrl+R`/`Ctrl+T`/`Alt+C`), `fzf-cdr` (`Ctrl+U`), `direnv`, Homebrew `zsh-autosuggestions` & `zsh-syntax-highlighting`, and `starship`.

## Setup on a new Mac

```bash
git clone https://github.com/NaoyaMiyagawa/dotfiles.git ~/dotfiles
cd ~/dotfiles
make install        # Symlink dotfiles into ~
make brew           # Install CLI tools, zsh plugins, and Laravel Herd from Brewfile
make gemini         # Symlink ~/.gemini/config and GEMINI.md (keeps auth outside git)
make t3themes       # Symlink T3 Code themes (run after T3 Code's first launch)
make launchagents   # Symlink and load cmux launchd plists
```

Other `Makefile` targets:
- `make list`: show entries managed by `make install`
- `make clean`: remove deployed symlinks from `~` (keeps this repo)
- `make help`: list all targets

## Machine-local untracked files

This repo is public. Keep employer names, work emails, and secrets in untracked local files:

| File | Purpose |
| --- | --- |
| `.config/git/conf.d/work.conf` | Work `[user]` identity, included automatically for repos under `~/dev/work/` |
| `.config/zsh/secrets.local.zsh` | CLI tokens needed by both humans and agent CLIs (e.g., Jira, Sentry) |
| `.config/zsh/secrets.human.local.zsh` | Optional human-only secrets (never sourced in agent shells) |
| `.claude/settings.local.json` | Machine- or work-specific Claude Code overrides |
| `.claude/scheduled-tasks/*/local.md` | Private repo/org lists referenced by tracked scheduled task skills |
