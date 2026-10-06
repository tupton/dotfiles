(( local_extension_calls += 1 ))
events+=(local)
function local-widget() { return 0 }
zle -N local-widget
alias local-example='print local'
typeset LOCAL_EXTENSION_PARAMETER=kept
