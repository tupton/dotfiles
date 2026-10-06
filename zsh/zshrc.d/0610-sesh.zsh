function sesh-sessions() {
  {
    exec </dev/tty
    exec <&1
    local session
    session=$(
      sesh list -H -i -d | fzf-tmux -p 75%,60% \
        --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
        --header '  ^a all ^t tmux ^g configs ^x zoxide ^f find' \
        --bind 'tab:down,btab:up' \
        --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list -H -i -d)' \
        --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -H -i -d -t)' \
        --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -H -i -d -c)' \
        --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -H -i -d -z)' \
        --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
        --preview-window 'right:55%' \
        --preview 'sesh preview {}'
    )
    zle reset-prompt &>/dev/null || true
    [[ -z "$session" ]] && return
    sesh connect "$session"
  }
}

(( ${+widgets[sesh-sessions]} )) || zle -N sesh-sessions
bindkey -M emacs '\es' sesh-sessions
bindkey -M vicmd '\es' sesh-sessions
bindkey -M viins '\es' sesh-sessions
