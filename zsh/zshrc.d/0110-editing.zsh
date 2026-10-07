# Choose the editor only after base PATH and mise activation.

command -v vim &>/dev/null && export EDITOR=vim
command -v nvim &>/dev/null && export EDITOR=nvim

# This aliases main to viins; it does not reset viins/vicmd's existing bindings.
bindkey -v
