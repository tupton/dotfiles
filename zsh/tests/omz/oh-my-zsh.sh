# A minimal stand-in: validate prerequisites, simulate mise and Tab registration.
(( omz_init_calls += 1 ))
events+=(omz)
[[ "$plugins[1]" == mise ]] || fail 'mise is not the first plugin'
(( ${fpath[(Ie)$TEST_BREW_PREFIX/share/zsh/site-functions]} )) || fail 'Completion path arrived after compinit'
[[ "$path[1]" == "$HOME/.local/bin" ]] || fail 'Local bin arrived after plugin guards'
autoload -Uz add-zsh-hook
function _mise_hook() { (( mise_refresh_calls += 1 )); return 0 }
function _mise_hook_precmd() { return 0 }
_mise_hook
add-zsh-hook precmd _mise_hook_precmd
bindkey -e
if (( ${plugins[(Ie)fzf-tab]} )); then
    function fzf-tab-complete() { return 0 }
    zle -N fzf-tab-complete
    bindkey -M emacs '^I' fzf-tab-complete
    bindkey -M viins '^I' fzf-tab-complete
fi
ZSH_AUTOSUGGEST_STRATEGY=(history)
