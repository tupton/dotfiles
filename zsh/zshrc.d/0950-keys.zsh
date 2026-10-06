# Personal Insert-mode bindings only. Atuin/fzf keep their inherited defaults;
# loading fzf before Atuin resolves their overlapping Ctrl-R assignments.
bindkey -M viins '^S' history-incremental-search-forward
bindkey -M viins '^P' history-search-backward
bindkey -M viins '^N' history-search-forward

# Push the current command to the stack, run another command, then pop it.
bindkey -M viins '^Q' push-input

autoload -U edit-command-line
(( ${+widgets[edit-command-line]} )) || zle -N edit-command-line
bindkey -M viins '^X^E' edit-command-line

# Home, End, Delete, and Backspace. Ctrl-H keeps zsh's vi defaults.
bindkey -M viins '^[[1~' beginning-of-line
bindkey -M viins '^[[4~' end-of-line
bindkey -M viins '^[[3~' delete-char
bindkey -M viins '^?' backward-delete-char
