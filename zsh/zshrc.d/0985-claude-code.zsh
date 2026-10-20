# Claude Code sets CLAUDECODE. Leave normal interactive shells unchanged.
if [[ -n $CLAUDECODE ]]; then
    # Leave unmatched globs such as --include=*.py literal.
    # Treat leading = as text so echo ===== does not look up a command.
    unsetopt nomatch equals

    # Remove personal aliases so helpers such as g() can be defined.
    unalias -a

    # Claude Code restores its inherited PATH, but preserves snapshot functions.
    # Call the system sed so macOS-style sed -i '' works.
    function sed { /usr/bin/sed "$@"; }
fi
