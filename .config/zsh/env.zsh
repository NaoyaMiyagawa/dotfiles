##############################################################################
# Env
#
# Shared non-secret environment variables loaded for both humans and agents.
##############################################################################

# ls
export LS_COLORS="uu=37"
# bat
export BAT_THEME="TwoDark"
# obsidian wiki vault (exported only on machines where the vault exists; override before sourcing if located elsewhere)
if [[ -d "${OBSIDIAN_VAULT:-$HOME/Documents/Obsidian/main}" ]]; then
    export OBSIDIAN_VAULT="${OBSIDIAN_VAULT:-$HOME/Documents/Obsidian/main}"
fi
# git-branch-sweep: protect my worktree-home branches from being swept
export GIT_BRANCH_SWEEP_PROTECT='local/*'
