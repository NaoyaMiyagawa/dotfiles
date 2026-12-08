##############################################################################
# .zprofile
#
# Runs for login shells (human terminals and some task runners).
# Keep human-only interactive hooks out of here; .zshrc handles them behind
# the _dotfiles_is_human guard.
##############################################################################

# Added by OrbStack: command-line tools and integration
if _dotfiles_is_human; then
    source ~/.orbstack/shell/init.zsh 2>/dev/null || :
fi
