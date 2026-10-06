# Establish executable discovery before Oh My Zsh, mise, editor selection, or
# command -v guards. Unique arrays also prevent reload/FPATH inheritance growth.
typeset -gU path fpath

() {
    local prefix
    path=(/usr/local/bin /usr/local/sbin "${path[@]}")

    if [[ -z ${_dotfiles_brew_loaded-} ]]; then
        if [[ -x /opt/homebrew/bin/brew ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
            typeset -g _dotfiles_brew_loaded=1
        elif [[ -x /usr/local/bin/brew ]]; then
            eval "$(/usr/local/bin/brew shellenv)"
            typeset -g _dotfiles_brew_loaded=1
        fi
    fi
    if command -v brew &>/dev/null; then
        prefix="$(brew --prefix)"
        path=("$prefix"/opt/ruby/bin
            "$prefix"/opt/perl/bin
            "$prefix"/opt/php/bin
            "$prefix"/opt/gnu-sed/libexec/gnubin
            "${path[@]}")
        if [[ -z ${CFG_EXCLUDE_HOMEBREW_PYTHON:-} ]]; then
            path=("$prefix"/opt/python/bin "$prefix"/opt/python/libexec/bin "${path[@]}")
        fi
        [[ ! -d "$prefix/opt/protobuf@3/bin" ]] || path=("$prefix/opt/protobuf@3/bin" "${path[@]}")
    fi

    [[ ! -d "$HOME/.cargo/bin" ]] || path=("$HOME/.cargo/bin" "${path[@]}")
    [[ ! -d "$HOME/go/bin" ]] || path=("$HOME/go/bin" "${path[@]}")
    [[ ! -d "$HOME/.yarn/bin" ]] || path=("$HOME/.yarn/bin" "$HOME/.config/yarn/global/node_modules/.bin" "${path[@]}")
    [[ ! -d "$HOME/.deno/bin" ]] || path=("$HOME/.deno/bin" "${path[@]}")
    path=("$HOME/.local/bin" "${path[@]}")
}
export PATH
