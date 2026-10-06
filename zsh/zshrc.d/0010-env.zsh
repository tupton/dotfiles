# Shell-wide defaults, independent of optional integrations.
export HISTSIZE=65535
export SAVEHIST=$HISTSIZE

# Color, compact output, no screen clearing, case-insensitive search, four-column
# tabs, and a two-line offset for search matches.
export LESS="-R -s -X -F -i -x4 -j2"
export BTTF_LOCALE="en-US-u-hc-h23"
export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

if [[ -x /usr/libexec/java_home ]]; then
    JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
    export JAVA_HOME
fi
if [[ -t 0 ]]; then
    export GPG_TTY="$(tty)"
fi
