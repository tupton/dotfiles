# A stand-in for fzf --zsh, including its completion binding and fallback.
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

function fzf-completion() { zle ${fzf_default_completion:-expand-or-complete} }
if [[ -z ${fzf_default_completion-} ]]; then
    binding=$(bindkey '^I')
    [[ $binding == *undefined-key* ]] || fzf_default_completion=$binding[(s: :w)2]
    unset binding
fi
zle -N fzf-completion
bindkey '^I' fzf-completion
