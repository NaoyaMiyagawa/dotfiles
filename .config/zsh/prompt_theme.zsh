if (( $+commands[starship] )); then
    if (( $+functions[_dotfiles_cached_init] )); then
        _dotfiles_cached_init starship starship init zsh
    else
        eval "$(starship init zsh)"
    fi
else
    # Never install as a shell-startup side effect; starship is in the Brewfile.
    print -u2 "prompt_theme: starship not found: run 'make brew' in ~/dotfiles"
fi
