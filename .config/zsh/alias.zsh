##############################################################################
# Aliases
##############################################################################

# ----------------------------------------------------------------------------
# General (defining with the global -g option expands even in the middle of a command)
# ----------------------------------------------------------------------------
alias -g C='| pbcopy' # copy
alias -g G='| grep'   # grep

# ----------------------------------------------------------------------------
# General
# ----------------------------------------------------------------------------
# become interactive when overwriting
alias cp='cp -i'
alias mv='mv -i'

alias l='ls'
alias ll='ls -l'
alias lla='ls -la'
alias cd-='fuzzy-cd'
alias v-='vim `fzf`'
# `..` is a fuzzy parent-dir picker defined in function.zsh (nearest parent
# first, so `..`<Enter> still == cd ..). `...`/`....` stay as instant jumps.
alias ...='cd ../..'
alias ....='cd ../../..'
alias cdb='cd-bookmark'
alias cdg='cd-gitroot'
alias pwdc='pwd | tr -d "\n" | pbcopy'

# ----------------------------------------------------------------------------
# Git (human-only; replaces the subset of OMZ git aliases actually used)
# ----------------------------------------------------------------------------
alias gs='git switch'
alias gsm='git switch master'
alias grs='git restore'
alias gop='git open'
alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gb='git branch'
alias gc='git commit --verbose'
alias gcmsg='git commit --message'
alias gco='git checkout'
alias gd='git diff'
alias gds='git diff --staged'
alias gf='git fetch'
alias gl='git pull'
alias gp='git push'
alias gsta='git stash push'
alias gstp='git stash pop'
# lazygit
alias lg='lazygit'
# git town
alias gt='git town'

# ----------------------------------------------------------------------------
# eza ( https://github.com/eza-community/eza )
# ----------------------------------------------------------------------------
if builtin command -v eza >/dev/null; then
    alias eza='eza --group-directories-first --git'
    alias e='eza'
    alias el='eza -gl --time-style=long-iso'
    alias ee='eza -alg --time-style=long-iso'
    alias ela='eza -alg --time-style=long-iso'
    alias et='eza -T -L 1'
    alias eta='eza -aT -L 1'

    alias ls="eza"
fi

# ----------------------------------------------------------------------------
# bat ( https://github.com/sharkdp/bat )
# ----------------------------------------------------------------------------
if builtin command -v bat >/dev/null; then
    alias bat='bat --style="numbers,changes,header"'
    alias b='bat --style="numbers,changes,header"'

    alias cat="bat"
fi

# ----------------------------------------------------------------------------
# ripgrep ( https://github.com/BurntSushi/ripgrep )
# ----------------------------------------------------------------------------
if builtin command -v rg >/dev/null; then
    alias grep="rg"
fi

# ----------------------------------------------------------------------------
# docker
# ----------------------------------------------------------------------------
alias d='docker'
alias de='docker exec -it $(docker ps | fzf | cut -d " " -f 1) /bin/bash' # enter a docker container
alias dc='docker compose'

# ----------------------------------------------------------------------------
# PHP
# ----------------------------------------------------------------------------
# laravel php artisan
alias pa='php artisan'
# laravel sail
alias sail='[ -f sail ] && sh sail || sh vendor/bin/sail'

# ----------------------------------------------------------------------------
# Others
# ----------------------------------------------------------------------------

# fzf
alias fzf='fzf --reverse'

# tmux
alias tm='tmux'

# vscode
alias c.='code .'

# zsh-benchmark
alias zsh-benchmark='for i in {1..5}; do time zsh -ic exit; done'
