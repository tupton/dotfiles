# Final widget decoration, including widgets provided by installed-only files.
[[ -o interactive ]] || return 0
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor root line)

# Use a stable, hidden original-widget name when refreshing recreated widgets.
# Calling the plugin's full rebinder repeatedly also wraps its own saved
# originals, growing the wrapper graph on each reload.
() {
    local plugin="${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/plugins/F-Sy-H/F-Sy-H.plugin.zsh"
    local widget original callback
    if [[ -z ${_dotfiles_highlighting_loaded-} ]]; then
        if [[ -r "$plugin" && -d "${plugin:h}/functions" ]] && source "$plugin"; then
            typeset -g _dotfiles_highlighting_loaded=1
        fi
    elif (( ${+functions[_zsh_highlight_call_widget]} )); then
        for widget in ${(k)widgets}; do
            [[ "$widget" == .* || "$widget" == orig-s* || "$widget" == autosuggest-orig-* ]] && continue
            case "$widget" in
                run-help|which-command|beep|set-local-history|yank|zle-line-pre-redraw|zle-keymap-select) continue ;;
            esac
            case ${widgets[$widget]} in
                user:_zsh_highlight_widget_*|user:_dotfiles_highlight_widget_*|user:_zsh_autosuggest_bound_*|builtin) continue ;;
                user:*|completion:*) ;;
                *) continue ;;
            esac
            original=".dotfiles-highlight-$widget"
            callback="_dotfiles_highlight_widget_$widget"
            zle -A "$widget" "$original"
            # Capture the name: WIDGET is not reliable when another widget
            # invokes zle without -w (including autosuggestion wrappers).
            eval "function ${(q)callback}() { _zsh_highlight_call_widget ${(q)original} -- \"\$@\" }"
            zle -N "$widget" "$callback"
        done
    fi
}
