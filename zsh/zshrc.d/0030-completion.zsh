# Oh My Zsh owns compinit. Add completion search paths before it runs, not after
# plugins have wrapped the completion widgets.
typeset -gU fpath
if command -v brew &>/dev/null; then
    () {
        local prefix directory
        prefix="$(brew --prefix)"
        for directory in "$prefix/share/zsh-completions" "$prefix/share/zsh/site-functions"; do
            [[ ! -d "$directory" ]] || fpath=("$directory" "${fpath[@]}")
        done
    }
fi
