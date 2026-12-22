##############################################################################
# .zshenv
#
# Runs for EVERY zsh invocation (interactive, non-interactive, login, agent).
# Keep this fast, side-effect free, and safe for automated/AI agent shells.
##############################################################################

# ----------------------------------------------------------------------------
# Agent vs. Human detection
# ----------------------------------------------------------------------------
# Claude Code snapshots .zshrc in a non-TTY shell, so [[ -o interactive ]]
# alone is not enough to separate humans from agents. Check explicit agent
# markers as well as TTY status.
_dotfiles_is_agent() {
    [[ -n "${CLAUDECODE:-}${CLAUDE_CODE_ENTRYPOINT:-}${AI_AGENT:-}${CODEX_SANDBOX:-}${CODEX_THREAD_ID:-}${CODEX_CI:-}${ANTIGRAVITY_AGENT:-}${GEMINI_CLI:-}${CURSOR_AGENT:-}${T3_ACP_MCP_ENDPOINT:-}${CI:-}" ]]
}

_dotfiles_is_human() {
    [[ -o interactive && -t 0 && -t 1 ]] && ! _dotfiles_is_agent
}

# ----------------------------------------------------------------------------
# XDG Base Directory Specification
# ----------------------------------------------------------------------------
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# ----------------------------------------------------------------------------
# History
# ----------------------------------------------------------------------------
export HISTFILE="$XDG_STATE_HOME/zsh_history"
export HISTSIZE=30000
export SAVEHIST=30000

export TS_NODE_HISTORY="$XDG_STATE_HOME/ts_node_repl_history"
export NODE_REPL_HISTORY="$XDG_STATE_HOME/node_repl_history"
export SQLITE_HISTORY="$XDG_STATE_HOME/sqlite_history"
export MYSQL_HISTFILE="$XDG_STATE_HOME/mysql_history"
export PSQL_HISTORY="$XDG_STATE_HOME/psql_history"

# ----------------------------------------------------------------------------
# Editor & Pager (non-blocking defaults for agents and non-TTY shells)
# ----------------------------------------------------------------------------
if _dotfiles_is_human; then
    export EDITOR=vim
    unset VISUAL GIT_EDITOR PAGER GIT_PAGER
else
    export EDITOR=true
    export VISUAL=true
    export GIT_EDITOR=true
    export PAGER=cat
    export GIT_PAGER=cat
fi

# ----------------------------------------------------------------------------
# Shared PATH & environment
# ----------------------------------------------------------------------------
# Always source path.zsh and env.zsh (no exported guard): path.zsh is pure
# static array ops (<2ms), typeset -U dedupes idempotently, and fpath is not
# exported so nested shells (exec zsh) must rebuild it.
: "${DOTFILES_PATH:=$HOME/dotfiles}"
source "$DOTFILES_PATH/.config/zsh/path.zsh"
source "$DOTFILES_PATH/.config/zsh/env.zsh"

# Load machine-local CLI tokens (shared with agent CLIs like jira/sentry/gh).
# Put human-only secrets that agents should never see in secrets.human.local.zsh.
[[ -f "$DOTFILES_PATH/.config/zsh/secrets.local.zsh" ]] && source "$DOTFILES_PATH/.config/zsh/secrets.local.zsh"
if _dotfiles_is_human && [[ -f "$DOTFILES_PATH/.config/zsh/secrets.human.local.zsh" ]]; then
    source "$DOTFILES_PATH/.config/zsh/secrets.human.local.zsh"
fi
# Keep the Jira token out of child processes (package installs, build scripts).
# bin/jira passes it to the real CLI only.
(( ${+JIRA_API_TOKEN} )) && typeset -g +x JIRA_API_TOKEN

[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
