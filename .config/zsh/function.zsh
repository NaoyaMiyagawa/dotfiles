##############################################################################
# Functions
##############################################################################

# ----------------------------------------------------------------------------
# zsh hooks
# ----------------------------------------------------------------------------

# Emit OSC 7 so modern terminals (T3 Code, Ghostty, WezTerm, iTerm2) track $PWD.
_update_cwd() {
    printf "\e]7;file://%s%s\a" "$HOST" "$PWD"
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _update_cwd
_update_cwd  # emit once on shell start

# control commands to record in history
zshaddhistory() {
    local line="${1%%$'\n'}"
    local lsCmds="ls|ll|lla"
    local gitCmds="ga|gd|gds|gf|gst"

    [[ ! "$line" =~ "^(cd|$lsCmds|$gitCmds)($| )" ]]
}

# ----------------------------------------------------------------------------
# fuzzy-cd : change directory using fuzzy search
# ----------------------------------------------------------------------------
# NOTE: named `fuzzy-cd` (not `fd`) to avoid shadowing the sharkdp/fd binary
fuzzy-cd() {
    local dir
    if (( $+commands[fd] )); then
        dir=$(fd --type d \
            --exclude Music --exclude Library --exclude vendor --exclude vendors \
            --exclude node_modules --exclude dist --exclude build \
            . "${1:-.}" 2>/dev/null | fzf +m)
    else
        dir=$(find "${1:-.}" \( -path '*/\.*' \
            -o -path '\./Music/*' \
            -o -path '\./Library/*' \
            -o -path '*/vendor/*' \
            -o -path '*/vendors/*' \
            -o -path '*/node_modules/*' \
            -o -path '*/.git/*' \
            -o -path '*/dist/*' \
            -o -path '*/build/*' \
            \) -prune -o -type d -print 2>/dev/null | fzf +m)
    fi && [[ -n "$dir" ]] && cd "$dir"
}

# ----------------------------------------------------------------------------
# fssh : ssh connection using fuzzy search
# ----------------------------------------------------------------------------
fssh() {
    local sshLoginHost
    sshLoginHost=$(cat ~/.ssh/config | grep -i '^host' | awk '{print $2}' | fzf)

    if [ "$sshLoginHost" = "" ]; then
        # ex) Ctrl-C.
        return 1
    fi

    ssh ${sshLoginHost}
}

# ----------------------------------------------------------------------------
# fzf-cdr [Ctrl + U] : fuzzy search of recently visited directories
# ----------------------------------------------------------------------------
autoload -Uz cdr chpwd_recent_dirs
add-zsh-hook chpwd chpwd_recent_dirs
zstyle ':completion:*' recent-dirs-insert both
zstyle ':chpwd:*' recent-dirs-default true
zstyle ':chpwd:*' recent-dirs-max 1000
zstyle ':chpwd:*' recent-dirs-file "${XDG_CACHE_HOME:-$HOME/.cache}/chpwd-recent-dirs"
# fzf-cdr
function fzf-cdr () {
    local selected_dir="$(cdr -l | sed 's/^[0-9]\+ \+//' | awk -F" " '{print $2}' | fzf --prompt='cdr > ' --query "$LBUFFER")"
    if [[ -n "$selected_dir" ]]; then
        BUFFER="cd ${selected_dir}"
        zle accept-line
    fi
}
zle -N fzf-cdr
# NOTE: the `bindkey '^U' fzf-cdr` lives in .zshrc *after* `bindkey -e`.
# `bindkey -e` re-selects the emacs keymap and resets ^U to kill-whole-line,
# so binding it here (function.zsh runs earlier) would be clobbered.

# ----------------------------------------------------------------------------
# ..  : fuzzy-pick an ancestor of $PWD and cd into it
# ----------------------------------------------------------------------------
# Replaces the old `alias ..='cd ..'`. The nearest parent is listed first, so
# `..`<Enter> == cd .. (feels instant); scroll down to jump further up.
function ..() {
    local dir="$PWD"
    local -a parents
    while [[ "$dir" != "/" ]]; do
        dir="${dir:h}"
        parents+=("$dir")
    done
    (( ${#parents} )) || return 0  # already at /
    local selected
    selected="$(print -l -- "${parents[@]}" | fzf --prompt='cd ↑ > ')"
    [[ -n "$selected" ]] && cd -- "$selected"
}

# ----------------------------------------------------------------------------
# fbr : fuzzy search of local Git branches + git switch
# ----------------------------------------------------------------------------
fbr() {
    local branches branch
    branches=$(git branch -vv) &&
    branch=$(echo "$branches" | fzf +m) &&
    git switch $(echo "$branch" | awk '{print $1}' | sed "s/.* //")
}

# ----------------------------------------------------------------------------
# fbrm : fuzzy search of local + remote Git branches + git switch
# ----------------------------------------------------------------------------
fbrm() {
    local branches branch
    branches=$(git branch --all | grep -v HEAD) &&
    branch=$(echo "$branches" | fzf +m) &&
    git checkout $(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")
}

# ----------------------------------------------------------------------------
# fshow : Git commit browser
# ----------------------------------------------------------------------------
fshow() {
    git log --graph --color=always \
        --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" |
        fzf --ansi --no-sort --reverse --tiebreak=index --bind=ctrl-s:toggle-sort \
            --bind "ctrl-m:execute:
                (grep -o '[a-f0-9]\{7\}' | head -1 |
                xargs -I % sh -c 'git show --color=always % | less -R') << 'FZF-EOF'
                {}
                FZF-EOF"
}
