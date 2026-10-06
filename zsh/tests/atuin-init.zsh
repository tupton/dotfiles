(( atuin_init_calls += 1 ))
events+=(atuin)
ZSH_AUTOSUGGEST_STRATEGY=(atuin "${ZSH_AUTOSUGGEST_STRATEGY[@]}")
function _atuin_precmd() { return 0 }
function _atuin_preexec() { return 0 }
add-zsh-hook precmd _atuin_precmd
add-zsh-hook preexec _atuin_preexec
function _test_atuin_widget() { return 0 }
for widget in atuin-search atuin-search-viins atuin-up-search atuin-up-search-vicmd; do
    zle -N "$widget" _test_atuin_widget
done
unset widget
bindkey -M emacs '^R' atuin-search
bindkey -M viins '^R' atuin-search-viins
bindkey -M vicmd '/' atuin-search
bindkey -M vicmd 'k' atuin-up-search-vicmd
for keymap in emacs viins vicmd; do
    bindkey -M "$keymap" '^[[A' atuin-up-search
done
unset keymap
