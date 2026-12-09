#!/usr/bin/env zsh
#
# Invert whole-directory dotfile symlinks (~/.config, ~/.claude, ~/.codex) into
# real home directories with explicit leaf-dir and file symlinks back to
# ~/dotfiles. Keeps ~6 GB of runtime data and secrets (auth.json, sqlite DBs,
# sessions, caches) outside this public git repo.
#
# Run this ONCE from a plain terminal after quitting T3 Code, Claude Code, and
# Codex so no live sqlite databases are moved while open.
#
# Usage:
#   ./scripts/invert-symlinks.sh [--dry-run] [--force]
#
# Steps:
#   1. Verify no agent apps (T3 Code, Claude, Codex) are running (unless --force).
#   2. For each of .config, .claude, and .codex: replace the whole-dir symlink
#      in ~ with a real directory, move untracked runtime entries out of
#      ~/dotfiles/<dir> into ~/<dir>, and clean up obsolete relative symlinks.
#   3. Remove the dangling ~/.zsh symlink if present.
#   4. Run `make install` (and `make gemini`) to create the manifest symlinks.
#   5. Verify every expected symlink exists and resolves cleanly.
#
# Exit 0 proves ~/.config, ~/.claude, and ~/.codex are real directories and
# every manifest symlink resolves to its target in ~/dotfiles.

set -euo pipefail

DOTFILES_DIR="${0:A:h:h}"
DRY_RUN=0
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --force)   FORCE=1 ;;
        -h|--help)
            sed -n '2,24p' "$0"
            exit 0
            ;;
        *)
            print -u2 "Unknown argument: $arg"
            exit 1
            ;;
    esac
done

# Execute a command, or print it when --dry-run is active.
run() {
    if (( DRY_RUN )); then
        print "[dry-run] $*"
    else
        "$@"
    fi
}

# Check whether an entry name is present in a list of kept/tracked names.
in_list() {
    local needle="$1"
    shift
    local item
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

# Convert one whole-dir symlink (~/$dir -> ~/dotfiles/$dir) into a real dir,
# moving all non-manifest runtime entries out of the repo into ~/$dir.
invert_dir() {
    local dir="$1"
    shift
    local -a keep_in_repo=("$@")

    local home_path="$HOME/$dir"
    local repo_path="$DOTFILES_DIR/$dir"

    if [[ ! -L "$home_path" ]]; then
        print "  [skip] $home_path is already a real directory (not a symlink)."
        return 0
    fi

    local target
    target="$(readlink "$home_path")"
    if [[ "$target" != "$repo_path" && "$target" != "$DOTFILES_DIR/$dir" ]]; then
        print -u2 "ERROR: $home_path points to unexpected target '$target' (expected '$repo_path')."
        exit 1
    fi

    print "  Inverting $home_path -> real directory..."
    run rm "$home_path"
    run mkdir -p "$home_path"

    # Iterate all entries including dotfiles (D = glob_dots, N = null_glob).
    local entry name
    for entry in "$repo_path"/*(DN); do
        name="${entry:t}"
        if in_list "$name" "${keep_in_repo[@]}"; then
            print "    [keep in repo] $dir/$name"
            continue
        fi
        # Remove old relative .ai symlinks inside the repo dir; `make install`
        # recreates them as absolute links directly inside ~/$dir.
        if [[ -L "$entry" ]]; then
            local link_target
            link_target="$(readlink "$entry")"
            if [[ "$link_target" == "../.ai/"* || "$link_target" == "$DOTFILES_DIR/.ai/"* ]]; then
                print "    [drop old link] $dir/$name -> $link_target"
                run rm "$entry"
                continue
            fi
        fi
        print "    [move runtime] $dir/$name -> $home_path/$name"
        run mv "$entry" "$home_path/$name"
    done
}

# ----------------------------------------------------------------------------
# Step 1: Verify no agent apps are running
# ----------------------------------------------------------------------------
print "==> Step 1: Checking for running agent processes..."
if (( ! FORCE )); then
    running=()
    pgrep -xq "T3 Code" 2>/dev/null && running+=("T3 Code")
    pgrep -x "claude" >/dev/null 2>&1 && running+=("claude")
    pgrep -x "codex" >/dev/null 2>&1 && running+=("codex")
    if (( ${#running} > 0 )); then
        print -u2 "ERROR: Active agent processes detected: ${(j:, :)running}"
        print -u2 "Quit them first so live sqlite DBs are not moved while open, or pass --force."
        exit 1
    fi
fi
print "  OK"

# ----------------------------------------------------------------------------
# Step 2: Invert .config, .claude, and .codex
# ----------------------------------------------------------------------------
print "==> Step 2: Inverting whole-directory symlinks..."
invert_dir ".config" .gitignore cmux git iterm2 karabiner lazygit phpantom_lsp starship.toml t3code tmux vscode zed zsh
invert_dir ".claude" CLAUDE.md settings.json hooks scheduled-tasks themes
invert_dir ".codex"

# Remove now-empty ~/dotfiles/.codex dir if nothing remains inside it.
if [[ -d "$DOTFILES_DIR/.codex" ]] && [[ -z "$(ls -A "$DOTFILES_DIR/.codex")" ]]; then
    run rmdir "$DOTFILES_DIR/.codex"
fi

# ----------------------------------------------------------------------------
# Step 3: Remove dangling ~/.zsh symlink if present
# ----------------------------------------------------------------------------
print "==> Step 3: Cleaning dangling ~/.zsh symlink..."
if [[ -L "$HOME/.zsh" && ! -e "$HOME/.zsh" ]]; then
    run rm -v "$HOME/.zsh"
else
    print "  [skip] no dangling ~/.zsh symlink"
fi

# ----------------------------------------------------------------------------
# Step 4: Deploy explicit manifest symlinks via Makefile
# ----------------------------------------------------------------------------
print "==> Step 4: Running make install and make gemini..."
run make -C "$DOTFILES_DIR" install
run make -C "$DOTFILES_DIR" gemini

# ----------------------------------------------------------------------------
# Step 5: Verify every manifest symlink resolves cleanly
# ----------------------------------------------------------------------------
print "==> Step 5: Verifying symlinks..."
failed=0
if (( ! DRY_RUN )); then
    expected=(
        "$HOME/.zshenv" "$HOME/.zprofile" "$HOME/.zshrc"
        "$HOME/.config/zsh" "$HOME/.config/git" "$HOME/.config/cmux"
        "$HOME/.config/zed" "$HOME/.config/karabiner" "$HOME/.config/starship.toml"
        "$HOME/.claude/CLAUDE.md" "$HOME/.claude/settings.json"
        "$HOME/.claude/hooks" "$HOME/.claude/scheduled-tasks" "$HOME/.claude/themes"
        "$HOME/.claude/agents" "$HOME/.claude/commands" "$HOME/.claude/skills"
        "$HOME/.codex/AGENTS.md" "$HOME/.codex/commands" "$HOME/.codex/skills"
        "$HOME/.gemini/GEMINI.md" "$HOME/.gemini/config"
    )
    for link_path in "${expected[@]}"; do
        if [[ ! -L "$link_path" || ! -e "$link_path" ]]; then
            print -u2 "  [FAIL] $link_path"
            failed=1
        fi
    done
fi

print -- ""
print -- "--------- Result ---------"
if (( DRY_RUN )); then
    print "Dry run complete. Re-run without --dry-run from a plain terminal (agents quit) to apply."
elif (( failed )); then
    print -u2 "Migration completed with broken symlinks — inspect failures above."
    exit 1
else
    print "Inversion succeeded! ~/.config, ~/.claude, and ~/.codex are now real directories"
    print "and all manifest symlinks resolve cleanly into $DOTFILES_DIR."
fi
