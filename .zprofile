##############################################################################
# .zprofile
#
# Runs for login shells AFTER macOS /etc/zprofile (which invokes path_helper
# and reorders /usr/bin ahead of /opt/homebrew/bin). Re-source path.zsh here
# so Herd, mise, and Homebrew always beat /usr/bin in login shells too.
##############################################################################

: "${DOTFILES_PATH:=$HOME/dotfiles}"
source "$DOTFILES_PATH/.config/zsh/path.zsh"

# Added by OrbStack: command-line tools and integration
if _dotfiles_is_human; then
    source ~/.orbstack/shell/init.zsh 2>/dev/null || :
fi
