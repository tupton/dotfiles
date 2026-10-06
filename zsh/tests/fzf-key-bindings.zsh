# A stand-in for the packaged fzf key-binding script, not its completion layer.
(( fzf_init_calls += 1 ))
for keymap in emacs viins vicmd; do
    bindkey -M "$keymap" '^R' fzf-history-widget
    bindkey -M "$keymap" '^T' fzf-file-widget
    bindkey -M "$keymap" '\ec' fzf-cd-widget
done
unset keymap
