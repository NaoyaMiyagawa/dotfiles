DOTPATH := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))

# Explicit symlink manifest: ~/.config, ~/.claude, ~/.codex, and ~/.gemini stay
# real directories so runtime data (auth.json, sqlite DBs, caches) never lives
# inside this public repo. Only tracked leaf dirs and config files are linked.
HOME_LINKS      := .zshenv .zprofile .zshrc
CONFIG_LINKS    := git karabiner mise phpantom_lsp starship.toml zed zhist zsh
CLAUDE_LINKS    := CLAUDE.md settings.json hooks scheduled-tasks themes
CLAUDE_AI_LINKS := agents commands skills
CODEX_AI_LINKS  := commands skills

.DEFAULT_GOAL := help

.PHONY: setup install brew test list clean help check-uninverted

check-uninverted:
	@for dir in .config .claude .codex; do \
		if [ -L "$(HOME)/$$dir" ]; then \
			echo "ERROR: $(HOME)/$$dir is a whole-directory symlink. Replace it with a real directory before running make install." >&2; \
			exit 1; \
		fi; \
	done

setup: install brew ## Full new-Mac bootstrap (symlinks, Brewfile, mise runtimes)
	@if command -v mise >/dev/null 2>&1; then \
		echo '==> Installing runtimes via mise.'; \
		mise install; \
	fi

install: check-uninverted ## Symlink dotfiles, agent configs, T3 themes, and enable repo git hooks
	@echo '==> Deploying dotfiles symlinks to home directory.'
	@mkdir -p $(HOME)/.config $(HOME)/.claude $(HOME)/.codex $(HOME)/.gemini
	@$(foreach val,$(HOME_LINKS),ln -sfnv $(DOTPATH)/$(val) $(HOME)/$(val);)
	@$(foreach val,$(CONFIG_LINKS),ln -sfnv $(DOTPATH)/.config/$(val) $(HOME)/.config/$(val);)
	@$(foreach val,$(CLAUDE_LINKS),ln -sfnv $(DOTPATH)/.claude/$(val) $(HOME)/.claude/$(val);)
	@$(foreach val,$(CLAUDE_AI_LINKS),ln -sfnv $(DOTPATH)/.ai/$(val) $(HOME)/.claude/$(val);)
	@ln -sfnv $(DOTPATH)/.ai/AGENTS.md $(HOME)/.codex/AGENTS.md
	@$(foreach val,$(CODEX_AI_LINKS),ln -sfnv $(DOTPATH)/.ai/$(val) $(HOME)/.codex/$(val);)
	@ln -sfnv $(DOTPATH)/.gemini/config $(HOME)/.gemini/config
	@ln -sfnv $(DOTPATH)/.gemini/GEMINI.md $(HOME)/.gemini/GEMINI.md
	@if [ -d "$(HOME)/.t3/userdata" ]; then \
		rmdir "$(HOME)/.t3/userdata/themes" 2>/dev/null || true; \
		ln -sfnv $(DOTPATH)/.config/t3code/themes $(HOME)/.t3/userdata/themes; \
	fi
	@git -C $(DOTPATH) config core.hooksPath .githooks

brew: ## Install CLI tools, zsh plugins, mise, zhist, and Herd from Brewfile
	@echo '==> Installing CLI tools via brew bundle.'
	brew bundle --file=$(DOTPATH)/Brewfile

test: ## Verify shell/JSON syntax, login/agent shell invariants, and Claude hook tests
	@echo '==> Checking zsh & bash syntax...'
	@zsh -n $(DOTPATH)/.zshenv $(DOTPATH)/.zprofile $(DOTPATH)/.zshrc $(DOTPATH)/.config/zsh/*.zsh $(DOTPATH)/.githooks/pre-commit
	@bash -n $(DOTPATH)/.claude/hooks/*.sh $(DOTPATH)/bin/ccstatusline-rounded
	@echo '==> Checking JSON configs...'
	@jq empty $(DOTPATH)/.claude/settings.json $(DOTPATH)/.claude/themes/*.json $(DOTPATH)/.config/t3code/themes/*.json $(DOTPATH)/.gemini/config/skills.json
	@echo '==> Checking login shell PATH order...'
	@env -i HOME="$(HOME)" PATH=/usr/bin:/bin zsh -lc '[[ "$$(command -v git)" == /opt/homebrew/* ]] || { echo "FAIL: git=$$(command -v git)" >&2; exit 1; }'
	@echo '==> Checking agent shell isolation...'
	@env -i HOME="$(HOME)" PATH=/usr/bin:/bin CLAUDECODE=1 zsh -c ' \
		source "$(HOME)/.zshenv"; source "$(HOME)/.zshrc"; \
		[[ "$$EDITOR" == "true" && "$$PAGER" == "cat" ]] || { echo "FAIL: EDITOR=$$EDITOR PAGER=$$PAGER" >&2; exit 1; }; \
		n=$$(alias | grep -vE "^(run-help|which-command)=" | wc -l | tr -d " "); \
		[[ "$$n" == "0" ]] || { echo "FAIL: custom aliases=$$n" >&2; exit 1; }'
	@JIRA_API_TOKEN=dummy zsh -c '! printenv JIRA_API_TOKEN >/dev/null' || { echo "FAIL: JIRA_API_TOKEN is exported to child processes" >&2; exit 1; }
	@echo '==> Checking cached interactive init helper...'
	@tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
		XDG_CACHE_HOME="$$tmp" DOTPATH="$(DOTPATH)" zsh -f -i -c ' \
			source "$$DOTPATH/.config/zsh/path.zsh"; \
			eval "$$(sed -n "/^_dotfiles_cached_init()/,/^}/p" "$$DOTPATH/.zshrc")"; \
			for item in "fzf:fzf --zsh" "zhist:zhist init zsh" "direnv:direnv hook zsh" "starship:starship init zsh"; do \
				cmd=$${item%%:*}; args=($${=item#*:}); \
				(( $$+commands[$$cmd] )) || continue; \
				_dotfiles_cached_init "$$cmd" "$${args[@]}"; \
				files=("$$XDG_CACHE_HOME/zsh/$${cmd}-"*.zsh(N)); \
				(( $${#files} == 1 )) || { echo "FAIL: cache missing for $$cmd" >&2; exit 1; }; \
			done' </dev/null >/dev/null 2>&1
	@echo '==> Running Claude hook test suites...'
	@for t in $(DOTPATH)/.claude/hooks/*.test.sh; do bash "$$t"; done
	@echo '==> All checks passed.'

list: ## Show all managed dotfile symlinks
	@echo "==> Home (~):"
	@$(foreach val,$(HOME_LINKS),echo "  ~/$(val) -> $(DOTPATH)/$(val)";)
	@echo "==> Config (~/.config):"
	@$(foreach val,$(CONFIG_LINKS),echo "  ~/.config/$(val) -> $(DOTPATH)/.config/$(val)";)
	@echo "==> Claude (~/.claude):"
	@$(foreach val,$(CLAUDE_LINKS),echo "  ~/.claude/$(val) -> $(DOTPATH)/.claude/$(val)";)
	@$(foreach val,$(CLAUDE_AI_LINKS),echo "  ~/.claude/$(val) -> $(DOTPATH)/.ai/$(val)";)
	@echo "==> Codex (~/.codex):"
	@echo "  ~/.codex/AGENTS.md -> $(DOTPATH)/.ai/AGENTS.md"
	@$(foreach val,$(CODEX_AI_LINKS),echo "  ~/.codex/$(val) -> $(DOTPATH)/.ai/$(val)";)
	@echo "==> Gemini (~/.gemini):"
	@echo "  ~/.gemini/config -> $(DOTPATH)/.gemini/config"
	@echo "  ~/.gemini/GEMINI.md -> $(DOTPATH)/.gemini/GEMINI.md"
	@echo "==> T3 Code:"
	@echo "  ~/.t3/userdata/themes -> $(DOTPATH)/.config/t3code/themes"

clean: check-uninverted ## Remove managed dotfile symlinks from ~ (keeps repo and runtime data)
	@echo '==> Removing managed dotfile symlinks from home directory...'
	@$(foreach val,$(HOME_LINKS),[ -L $(HOME)/$(val) ] && rm -v $(HOME)/$(val) || true;)
	@$(foreach val,$(CONFIG_LINKS),[ -L $(HOME)/.config/$(val) ] && rm -v $(HOME)/.config/$(val) || true;)
	@$(foreach val,$(CLAUDE_LINKS),[ -L $(HOME)/.claude/$(val) ] && rm -v $(HOME)/.claude/$(val) || true;)
	@$(foreach val,$(CLAUDE_AI_LINKS),[ -L $(HOME)/.claude/$(val) ] && rm -v $(HOME)/.claude/$(val) || true;)
	@[ -L $(HOME)/.codex/AGENTS.md ] && rm -v $(HOME)/.codex/AGENTS.md || true
	@$(foreach val,$(CODEX_AI_LINKS),[ -L $(HOME)/.codex/$(val) ] && rm -v $(HOME)/.codex/$(val) || true;)
	@[ -L $(HOME)/.gemini/config ] && rm -v $(HOME)/.gemini/config || true
	@[ -L $(HOME)/.gemini/GEMINI.md ] && rm -v $(HOME)/.gemini/GEMINI.md || true
	@[ -L $(HOME)/.t3/userdata/themes ] && rm -v $(HOME)/.t3/userdata/themes || true

help: ## Self-documented Makefile
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
