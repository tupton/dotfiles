# Final widget decoration, including widgets provided by installed-only files.
[[ -o interactive ]] || return 0

() {
    local plugin="${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/plugins/F-Sy-H/F-Sy-H.plugin.zsh"
    if [[ -r "$plugin" && -d "${plugin:h}/functions" ]]; then
        source "$plugin"
    fi
}
