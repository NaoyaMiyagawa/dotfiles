##############################################################################
# .zshrc
#
# Interactive shell setup. Agent and non-TTY shells return immediately so they
# run in a plain, predictable zsh with zero aliases, plugins, or prompt hooks.
##############################################################################

# macOS /etc/zshrc resets interactive history defaults, so restore ours first.
export HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh_history"
export HISTSIZE=30000
export SAVEHIST=30000

# Stop here for AI coding agents and non-TTY shells.
_dotfiles_is_human || return 0

: "${DOTFILES_PATH:=$HOME/dotfiles}"

# ----------------------------------------------------------------------------
# Functions & Aliases (human-only)
# ----------------------------------------------------------------------------
source "$DOTFILES_PATH/.config/zsh/function.zsh"
source "$DOTFILES_PATH/.config/zsh/alias.zsh"

# ----------------------------------------------------------------------------
# General & Keybindings
# ----------------------------------------------------------------------------
bindkey -e
bindkey "[D" backward-word
bindkey "[C" forward-word
# Ctrl-U: fuzzy search of recently-visited dirs (fzf-cdr, defined in function.zsh).
# Must come after `bindkey -e`, which otherwise resets ^U to kill-whole-line.
bindkey '^U' fzf-cdr

# Automatically display timing statistics for commands taking >= 3s.
REPORTTIME=3

# ----------------------------------------------------------------------------
# Completion
# ----------------------------------------------------------------------------
autoload -U colors && colors
zstyle ':completion:*' list-colors "${LS_COLORS}"
zstyle ':completion:*:default' menu select=2
zstyle ':completion::complete:*' use-cache true
zstyle ':completion:*' keep-prefix
zstyle ':completion:*' recent-dirs-insert both
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*:cd:*' ignore-parents parent pwd
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:cd:*:directory-stack' menu yes select
zstyle ':completion:*:*:cd:*:local-directories' menu yes select
zstyle ':completion:*:*:cd:*:path-directories' menu yes select
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}completing %B%d%b%f'

setopt always_last_prompt
setopt auto_cd
setopt auto_list
setopt auto_menu
setopt auto_param_slash
setopt complete_in_word
setopt extended_glob
setopt glob
setopt glob_complete
setopt list_types
setopt magic_equal_subst
setopt mark_dirs
setopt numeric_glob_sort

# ----------------------------------------------------------------------------
# History
# ----------------------------------------------------------------------------
setopt auto_pushd
setopt extended_history
setopt hist_expand
setopt hist_expire_dups_first
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_no_store
setopt hist_reduce_blanks
setopt hist_save_no_dups
setopt hist_verify
setopt inc_append_history
setopt interactive_comments
setopt no_beep
setopt print_eight_bit
setopt share_history

# ----------------------------------------------------------------------------
# Cached compinit
# ----------------------------------------------------------------------------
autoload -Uz compinit
# Skip compaudit on every startup: load cached dump with -C, and rebuild +
# byte-compile in the background when >24h old.
() {
    local zdump=${ZDOTDIR:-$HOME}/.zcompdump
    if [[ -f $zdump ]]; then
        compinit -C -d $zdump
        local -a stale=(${zdump}(#qNmh+24))
        if ((${#stale})); then
            (
                zmodload zsh/system
                local tmp=${zdump}.new.$sysparams[pid]
                # compinit keeps inherited maps, which would carry uninstalled commands forward.
                unset _comps _services _patcomps _postpatcomps _compautos
                autoload -Uz compinit &&
                    compinit -i -d $tmp &&
                    mv -f $tmp $zdump &&
                    zcompile $zdump
            ) &>/dev/null &!
        fi
    else
        compinit -d $zdump
        zcompile $zdump
    fi
}

# ----------------------------------------------------------------------------
# Interactive tooling (lean human zsh, no plugin manager)
# ----------------------------------------------------------------------------
# fzf: borderless Tokyo-Night / twilight-blue styling matching zhist
export FZF_DEFAULT_OPTS="\
--height=45% \
--layout=reverse \
--border=none \
--margin=0,1 \
--padding=0 \
--info=inline-right \
--pointer='▎' \
--marker='✓' \
--color=bg+:#283457,fg:#c0caf5,fg+:#ffffff,hl:#e0af68,hl+:#ffcf70,pointer:#7aa2f7,prompt:#7aa2f7,gutter:-1,separator:#2f3549,info:#565f89"

# Cache static shell-init scripts by resolved binary version + mtime so new tabs
# source byte-compiled zsh (~1ms) instead of forking four `init zsh` processes (~35ms).
_dotfiles_cached_init() {
    local cmd=$1; shift
    local bin=${commands[$cmd]:-}
    [[ -n $bin ]] || return 1
    local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
    local ver=${${${bin:A}:h:h}:t}
    local cache="$cache_dir/${cmd}-${ver}.zsh"
    if [[ ! -f $cache || $bin -nt $cache ]]; then
        local tmp="$cache_dir/.${cmd}.tmp.$$"
        if mkdir -p "$cache_dir" 2>/dev/null && "$@" >"$tmp" 2>/dev/null && [[ -s $tmp ]]; then
            rm -f "$cache_dir/${cmd}-"*.zsh*(N)
            mv -f "$tmp" "$cache"
            zcompile "$cache" 2>/dev/null || true
        else
            rm -f "$tmp" 2>/dev/null
            eval "$("$@")"
            return
        fi
    fi
    source "$cache"
}

# fzf: Ctrl-T file search, Alt-C cd (zhist below owns Ctrl-R)
(( $+commands[fzf] )) && _dotfiles_cached_init fzf fzf --zsh

# zhist (babarot/zsh-history): Ctrl-R history search with date separators & repo/worktree scopes
(( $+commands[zhist] )) && _dotfiles_cached_init zhist zhist init zsh

# mise: direct PATH activation in interactive shells (computes live PATH, so never cached;
# agents use mise/shims from path.zsh)
if (( $+commands[mise] )); then
    eval "$(mise activate zsh)"
fi

# direnv (human interactive shells only)
(( $+commands[direnv] )) && _dotfiles_cached_init direnv direnv hook zsh

# Homebrew zsh plugins (install via `make brew`)
if [[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#55aa55,bg=white,underline"
    source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# Prompt theme (starship)
source "$DOTFILES_PATH/.config/zsh/prompt_theme.zsh"
unfunction _dotfiles_cached_init

export PATH="$HOME/.local/bin:$PATH"


# Herd injected PHP 8.5 configuration.
export HERD_PHP_85_INI_SCAN_DIR="/Users/miyagawa/Library/Application Support/Herd/config/php/85"


# Herd injected PHP 8.4 configuration.
export HERD_PHP_84_INI_SCAN_DIR="/Users/miyagawa/Library/Application Support/Herd/config/php/84"
