##############################################################################
# Env
#
# Shared non-secret environment variables loaded for both humans and agents.
##############################################################################

# ls
export LS_COLORS="uu=37"
# bat
export BAT_THEME="TwoDark"
# obsidian wiki vault (per-machine location; override if the vault lives elsewhere)
export OBSIDIAN_VAULT="$HOME/Documents/Obsidian/main"
# git-branch-sweep: protect my worktree-home branches from being swept
export GIT_BRANCH_SWEEP_PROTECT='local/*'
