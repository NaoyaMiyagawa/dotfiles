DOTPATH := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))
PLISTS  := $(notdir $(wildcard $(DOTPATH)/.config/cmux/*.plist))

# Explicit symlink manifest: ~/.config, ~/.claude, and ~/.codex stay real
# directories so runtime data (auth.json, sqlite DBs, caches) never lives
# inside this public repo. Only tracked leaf dirs and config files are linked.
HOME_LINKS      := .zshenv .zprofile .zshrc .vimrc .vim .stylelintrc.js
CONFIG_LINKS    := cmux git iterm2 karabiner lazygit phpantom_lsp starship.toml tmux zed zsh
CLAUDE_LINKS    := CLAUDE.md settings.json hooks scheduled-tasks themes
CLAUDE_AI_LINKS := agents commands skills
CODEX_AI_LINKS  := commands skills

.DEFAULT_GOAL := help

.PHONY: list install brew launchagents t3themes gemini clean help check-uninverted

check-uninverted:
	@for dir in .config .claude .codex; do \
		if [ -L "$(HOME)/$$dir" ]; then \
			echo "ERROR: $(HOME)/$$dir is still a whole-directory symlink." >&2; \
			echo "Run ./scripts/invert-symlinks.sh from a plain terminal (with agents quit) first." >&2; \
			exit 1; \
		fi; \
	done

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

install: check-uninverted ## Symlink tracked dotfiles and agent configs into ~
	@echo '==> Deploying dotfiles symlinks to home directory.'
	@mkdir -p $(HOME)/.config $(HOME)/.claude $(HOME)/.codex
	@$(foreach val,$(HOME_LINKS),ln -sfnv $(DOTPATH)/$(val) $(HOME)/$(val);)
	@$(foreach val,$(CONFIG_LINKS),ln -sfnv $(DOTPATH)/.config/$(val) $(HOME)/.config/$(val);)
	@$(foreach val,$(CLAUDE_LINKS),ln -sfnv $(DOTPATH)/.claude/$(val) $(HOME)/.claude/$(val);)
	@$(foreach val,$(CLAUDE_AI_LINKS),ln -sfnv $(DOTPATH)/.ai/$(val) $(HOME)/.claude/$(val);)
	@ln -sfnv $(DOTPATH)/.ai/AGENTS.md $(HOME)/.codex/AGENTS.md
	@$(foreach val,$(CODEX_AI_LINKS),ln -sfnv $(DOTPATH)/.ai/$(val) $(HOME)/.codex/$(val);)

brew: ## Install CLI tools, zsh plugins, and Herd from the Brewfile
	@echo '==> Installing CLI tools via brew bundle.'
	brew bundle --file=$(DOTPATH)/Brewfile

launchagents: ## Symlink launchd plists into ~/Library/LaunchAgents and load them
	@$(foreach val,$(PLISTS),ln -sfnv $(DOTPATH)/.config/cmux/$(val) $(HOME)/Library/LaunchAgents/$(val);)
	@$(foreach val,$(PLISTS),launchctl bootstrap gui/$$(id -u) $(HOME)/Library/LaunchAgents/$(val) 2>/dev/null || true;)

t3themes: ## Symlink T3 Code's themes folder to .config/t3code/themes (run after T3 Code's first launch)
	@rmdir $(HOME)/.t3/userdata/themes 2>/dev/null || true
	@ln -sfnv $(DOTPATH)/.config/t3code/themes $(HOME)/.t3/userdata/themes

gemini: ## Symlink ~/.gemini/config and GEMINI.md to dotfiles/.gemini (keeps auth tokens outside git)
	@mkdir -p $(HOME)/.gemini
	@ln -sfnv $(DOTPATH)/.gemini/config $(HOME)/.gemini/config
	@ln -sfnv $(DOTPATH)/.gemini/GEMINI.md $(HOME)/.gemini/GEMINI.md

clean: check-uninverted ## Remove managed dotfile symlinks from ~ (keeps repo and runtime data)
	@echo '==> Removing managed dotfile symlinks from home directory...'
	@$(foreach val,$(HOME_LINKS),[ -L $(HOME)/$(val) ] && rm -v $(HOME)/$(val) || true;)
	@$(foreach val,$(CONFIG_LINKS),[ -L $(HOME)/.config/$(val) ] && rm -v $(HOME)/.config/$(val) || true;)
	@$(foreach val,$(CLAUDE_LINKS),[ -L $(HOME)/.claude/$(val) ] && rm -v $(HOME)/.claude/$(val) || true;)
	@$(foreach val,$(CLAUDE_AI_LINKS),[ -L $(HOME)/.claude/$(val) ] && rm -v $(HOME)/.claude/$(val) || true;)
	@[ -L $(HOME)/.codex/AGENTS.md ] && rm -v $(HOME)/.codex/AGENTS.md || true
	@$(foreach val,$(CODEX_AI_LINKS),[ -L $(HOME)/.codex/$(val) ] && rm -v $(HOME)/.codex/$(val) || true;)

help: ## Self-documented Makefile
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
