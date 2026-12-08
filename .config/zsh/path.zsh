##############################################################################
# Path
#
# Loaded once via .zshenv so humans and AI agents see the exact same PATH.
##############################################################################

typeset -gU PATH path
typeset -gU FPATH fpath

# asdf (0.16+) uses a binary; keep data dir explicit for shim path.
export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$HOME/.asdf}"

# pnpm <11 put global bins directly in $PNPM_HOME; pnpm 11 uses $PNPM_HOME/bin.
export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"

# Completions installed by tools (e.g. sentry-cli); must be on fpath before
# compinit runs in .zshrc.
fpath=("$HOME/.local/share/zsh/site-functions"(N-/) $fpath)

# Static Apple Silicon Homebrew env (avoids ~22ms `brew shellenv` subprocess
# on every cold shell; re-verify with `/opt/homebrew/bin/brew shellenv` if
# Homebrew ever changes its exported vars).
if [[ "$OSTYPE" == darwin* ]] && [[ -d /opt/homebrew ]]; then
    export HOMEBREW_PREFIX="/opt/homebrew"
    export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
    export HOMEBREW_REPOSITORY="/opt/homebrew"
    fpath=("/opt/homebrew/share/zsh/site-functions"(N-/) $fpath)
    path=("/opt/homebrew/bin"(N-/) "/opt/homebrew/sbin"(N-/) $path)
    [[ -n "${MANPATH:-}" ]] && export MANPATH=":${MANPATH#:}"
    export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
fi

# Laravel Herd (full app) INI scan dirs — dynamically exported for every
# installed PHP version so both humans and agents get the same extensions.
if [[ -d "$HOME/Library/Application Support/Herd/config/php" ]]; then
    for _herd_php_dir in "$HOME/Library/Application Support/Herd/config/php"/*(N/); do
        _herd_ver="${_herd_php_dir:t}"
        export "HERD_PHP_${_herd_ver}_INI_SCAN_DIR=$_herd_php_dir"
    done
    unset _herd_php_dir _herd_ver
elif [[ -d "$HOME/.config/herd-lite/bin" ]]; then
    # Fallback until full Herd is initialized.
    export PHP_INI_SCAN_DIR="$HOME/.config/herd-lite/bin${PHP_INI_SCAN_DIR:+:$PHP_INI_SCAN_DIR}"
fi

# Custom entries first, whatever brew shellenv/the environment provided next,
# system dirs last as a fallback (typeset -U dedupes, keeping first occurrence).
path=(
    # Laravel Herd (per-directory PHP shim for humans + agents; herd-lite fallback)
    "$HOME/Library/Application Support/Herd/bin"(N-/)
    "$HOME/.config/herd-lite/bin"(N-/)
    # asdf
    "$ASDF_DATA_DIR/shims"(N-/)
    # composer
    "$HOME/.composer/vendor/bin"(N-/)
    # yarn
    "$HOME/.yarn/bin"(N-/)
    "$HOME/.config/yarn/global/node_modules/.bin"(N-/)
    # cargo
    "$HOME/.cargo/bin"(N-/)
    # console-ninja
    "$HOME/.console-ninja/.bin"(N-/)
    # pnpm
    "$PNPM_HOME/bin"(N-/)
    "$PNPM_HOME"(N-/)
    # sonarqube-cli
    "$HOME/.local/share/sonarqube-cli/bin"(N-/)
    "$HOME/.local/bin"(N-/)
    # dotfiles helper scripts (cmux-pr-titles, ...)
    "${DOTFILES_PATH:-$HOME/dotfiles}/bin"(N-/)
    "$path[@]"
    '/usr/local/bin'(N-/)
    '/usr/local/sbin'(N-/)
    '/usr/bin'(N-/)
    '/usr/sbin'(N-/)
    '/bin'(N-/)
    '/sbin'(N-/)
)
