# A stand-in for the packaged fzf key-binding script, not its completion layer.
(( fzf_init_calls += 1 ))
function _test_fzf_widget() { return 0 }
for widget in fzf-history-widget fzf-file-widget fzf-cd-widget; do
    zle -N "$widget" _test_fzf_widget
done
unset widget
for keymap in emacs viins vicmd; do
    bindkey -M "$keymap" '^R' fzf-history-widget
    bindkey -M "$keymap" '^T' fzf-file-widget
    bindkey -M "$keymap" '\ec' fzf-cd-widget
done
unset keymap
