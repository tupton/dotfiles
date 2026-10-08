# A minimal stand-in: validate prerequisites and register plugin hooks and widgets.
(( omz_init_calls += 1 ))
events+=(omz)
[[ "$plugins[1]" == mise ]] || fail 'mise is not the first plugin'
(( ${fpath[(Ie)$TEST_BREW_PREFIX/share/zsh/site-functions]} )) || fail 'Completion path arrived after compinit'
[[ "$path[1]" == "$HOME/.local/bin" ]] || fail 'Local bin arrived after plugin guards'
autoload -Uz add-zsh-hook
typeset -gA test_completion_handlers
compdef() { test_completion_handlers[$2]=$1 }
function _mise_hook_precmd() { return 0 }
add-zsh-hook precmd _mise_hook_precmd
bindkey -e
if (( ${plugins[(Ie)fzf-tab]} )); then
    typeset -g _ftb_orig_widget="${${$(bindkey '^I')##* }:-expand-or-complete}"
    function disable-fzf-tab() {
        (( ${+_ftb_orig_widget} )) || return 0
        bindkey '^I' "$_ftb_orig_widget"
        unset _ftb_orig_widget
    }
    function fzf-tab-complete() { return 0 }
    zle -N fzf-tab-complete
    bindkey -M emacs '^I' fzf-tab-complete
    bindkey -M viins '^I' fzf-tab-complete
fi
ZSH_AUTOSUGGEST_STRATEGY=(history)
