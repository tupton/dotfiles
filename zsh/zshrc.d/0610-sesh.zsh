function sesh-sessions() {
  {
    exec </dev/tty
    exec <&1
    sesh picker -i -H -d --preview
    zle reset-prompt &>/dev/null || true
  }
}

zle -N sesh-sessions
bindkey -M emacs '\es' sesh-sessions
bindkey -M vicmd '\es' sesh-sessions
bindkey -M viins '\es' sesh-sessions
