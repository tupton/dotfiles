# Establish executable discovery before Oh My Zsh and editor selection.

typeset -gU path fpath

() {
    local prefix
    path=(/usr/local/bin /usr/local/sbin "${path[@]}")

    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    if command -v brew &>/dev/null; then
        prefix="$(brew --prefix)"
        path=("$prefix"/opt/ruby/bin
            "$prefix"/opt/perl/bin
            "$prefix"/opt/php/bin
            "$prefix"/opt/gnu-sed/libexec/gnubin
            "$prefix"/opt/python/bin
            "$prefix"/opt/python/libexec/bin
            "${path[@]}")
        [[ ! -d "$prefix/opt/protobuf@3/bin" ]] || path=("$prefix/opt/protobuf@3/bin" "${path[@]}")
    fi

    [[ ! -d "$HOME/.cargo/bin" ]] || path=("$HOME/.cargo/bin" "${path[@]}")
    [[ ! -d "$HOME/go/bin" ]] || path=("$HOME/go/bin" "${path[@]}")
    [[ ! -d "$HOME/.yarn/bin" ]] || path=("$HOME/.yarn/bin" "$HOME/.config/yarn/global/node_modules/.bin" "${path[@]}")
    [[ ! -d "$HOME/.deno/bin" ]] || path=("$HOME/.deno/bin" "${path[@]}")
    [[ ! -d "$HOME/.lmstudio/bin" ]] || path=("$HOME/.lmstudio/bin" "${path[@]}")
    [[ ! -d "$HOME/.omlx/bin" ]] || path=("$HOME/.omlx/bin" "${path[@]}")
    path=("$HOME/.local/bin" "${path[@]}")
}
export PATH

# brew shellenv exports FPATH. Keep it local so child shells do not inherit
# this shell's plugin paths and force Oh My Zsh to rebuild the completion dump.
typeset +x FPATH
