# vi style incremental search
bindkey '^S' history-incremental-search-forward
bindkey '^P' history-search-backward
bindkey '^N' history-search-forward

# push current command to stack, run a different command, pop from stack
bindkey '^Q' push-input

# edit command in EDITOR
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# home, end, delete, backspace
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char
bindkey '^?' backward-delete-char

if command -v atuin &>/dev/null && ((${+widgets[atuin-search]})); then
  bindkey -M viins '^r' atuin-search-viins
  bindkey -M vicmd '^r' atuin-search-vicmd
fi

# https://github.com/junegunn/fzf-git.sh/blob/d5b0a5dcd1e073b8bfca45338d5dfad3e5642471/fzf-git.sh#L185
is_in_git_repo() {
  git --no-optional-locks rev-parse --is-inside-work-tree &>/dev/null
}

_gf() {
  is_in_git_repo || return
  git fuzzy-files
}

_gb() {
  is_in_git_repo || return
  git fuzzy-branch
}

_gt() {
  is_in_git_repo || return
  git fuzzy-tag
}

_gh() {
  is_in_git_repo || return
  git fuzzy-hash
}

_gr() {
  is_in_git_repo || return
  git fuzzy-remote
}

_gs() {
  is_in_git_repo || return
  git fuzzy-stash
}

join-lines() {
  local item
  while read item; do
    echo -n "${(q)item} "
  done
}

bind-git-helper() {
  local c keymap
  for keymap in emacs viins vicmd; do
    bindkey -M "$keymap" -r '^G'
  done
  for c in $@; do
    eval "fzf-g$c-widget() { local result=\$(_g$c | join-lines); zle reset-prompt; LBUFFER+=\$result }"
    eval "zle -N fzf-g$c-widget"
    for keymap in emacs viins vicmd; do
      bindkey -M "$keymap" "^g^$c" "fzf-g$c-widget"
      bindkey -M "$keymap" "^g$c" "fzf-g$c-widget"
    done
  done
}

FZF_GIT_SH="${FZF_GIT_SH:-"$HOME"/.local/bin/fzf-git.sh}"
if command -v fzf &>/dev/null; then
  if [[ -r "$FZF_GIT_SH" ]]; then
    if [[ -z ${_dotfiles_fzf_git_loaded-} ]]; then
      for keymap in emacs viins vicmd; do
        bindkey -M "$keymap" -r '^G'
      done
      unset keymap
      source "$FZF_GIT_SH" && typeset -g _dotfiles_fzf_git_loaded=1
    fi
  else
    bind-git-helper f b t h r s
  fi
fi

unset -f bind-git-helper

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

zle -N sesh-sessions
bindkey -M emacs '\es' sesh-sessions
bindkey -M vicmd '\es' sesh-sessions
bindkey -M viins '\es' sesh-sessions
