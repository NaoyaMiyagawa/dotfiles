# Brewfile — curated CLI tools for this dotfiles environment.
#
# Apply on a new machine (after installing Homebrew and running `make install`):
#   make brew            # or: brew bundle --file=Brewfile
#
# Hand-maintained on purpose (NOT `brew bundle dump`) — add tools deliberately.
#
# Not on Homebrew, install separately:
#   ccstatusline (Claude statusline, avoids npx @latest startup delay):
#     pnpm add -g ccstatusline
#   sonar (SonarQube CLI):
#     curl -fsSL https://raw.githubusercontent.com/SonarSource/sonarqube-cli/refs/heads/master/user-scripts/install.sh | bash

# --- Search / navigation ---
brew "ripgrep"   # rg  — fast grep replacement
brew "fd"        # fast find replacement
brew "fzf"       # fuzzy finder (used by Ctrl-R, fzf-cdr, fuzzy-cd, fbr, fbrm, fshow, fssh, de)
brew "ast-grep"  # sg  — structural (AST) code search & rewrite

# --- Files / text ---
brew "bat"       # cat replacement with syntax highlighting
brew "eza"       # ls replacement
brew "sd"        # sed replacement for simple find/replace
brew "jq"        # JSON processor
brew "yq"        # YAML/JSON/TOML processor

# --- Shell / terminal ---
brew "starship"                 # prompt (eval'd in prompt_theme.zsh)
brew "zsh-autosuggestions"      # inline history suggestions (human-only .zshrc)
brew "zsh-syntax-highlighting"  # command syntax highlighting (human-only .zshrc)
brew "direnv"                   # per-directory env (human-only .zshrc)
brew "mise"                     # runtime version manager (Node, etc.)
tap "babarot/tap"
brew "babarot/tap/zhist"        # Ctrl-R zsh history TUI with date separators & repo scopes

# --- Git / dev workflow ---
brew "gh"        # GitHub CLI
brew "git-delta" # delta — syntax-highlighting diff pager
brew "git-town"  # high-level git branch workflows
brew "hyperfine" # command-line benchmarking
brew "tealdeer"  # tldr — example-first man pages
brew "jira-cli"  # jira — Jira from the terminal

# --- AI agent tooling ---
brew "rtk"       # Rust Token Killer — token-optimizing CLI proxy
brew "ffmpeg"    # agent-browser `record` encodes flow videos with it

# --- PHP ---
cask "herd"      # Laravel Herd (per-directory PHP shim for humans + agents)
