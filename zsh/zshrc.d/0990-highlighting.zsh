# Final widget decoration, including widgets provided by installed-only files.
[[ -o interactive ]] || return 0

# The built-in theme preview exceeds the default 1,000-character cutoff.
zstyle ':fsh:config' max-length 2000

() {
    local plugin="${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/plugins/F-Sy-H/F-Sy-H.plugin.zsh"
    if [[ -r "$plugin" && -d "${plugin:h}/functions" ]]; then
        source "$plugin" || return
        # Oh My Zsh runs compinit before this plugin adds its completion path.
        if (( ${+functions[compdef]} )); then
            autoload -Uz _fsh_theme _fsh_chroma
            compdef _fsh_theme fsh_theme
            compdef _fsh_chroma fsh_chroma
        fi
        # The plugin restores the saved theme when sourced. Applying a theme
        # revalidates and rewrites it, so only do that when it is not active.
        [[ ${_fsh_theme_name-} == clean ]] || fsh_theme -q clean
    fi
}
