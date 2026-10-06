# https://github.com/junegunn/fzf
if command -v fzf &>/dev/null; then
  export FZF_DEFAULT_COMMAND="fd --hidden --color always --type file"
  export FZF_DEFAULT_OPTS="--ansi"

  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  # CTRL-/ to toggle preview window position
  export FZF_CTRL_T_OPTS="
    --preview='(bat --color=always --style=header,grid,numbers --line-range :300 {} || cat {} || tree -C {}) 2>/dev/null | head -300'
    --preview-window=right:50%:border-left
    --bind='ctrl-/:change-preview-window(down|hidden|)'
    --layout=reverse
    --multi"

  # CTRL-/ to toggle small preview window to see the full command
  # CTRL-Y to copy the command into clipboard using pbcopy
  export FZF_CTRL_R_OPTS="
    --preview='echo {}' --preview-window=up:3:hidden:wrap
    --bind='ctrl-/:toggle-preview'
    --bind='ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'"

  export FZF_ALT_C_COMMAND='fd --hidden --color always --type directory'
  export FZF_ALT_C_OPTS="--preview 'tree -C {} | head -200'"

  export FZF_TMUX=1
  export FZF_TMUX_OPTS="-p80%,60%"

  # fzf --zsh also takes over Tab for ** completion. Source only the supported
  # key-binding script, leaving ordinary completion to fzf-tab.
  if [[ -z ${_dotfiles_fzf_loaded-} ]]; then
    () {
      local script
      local -a candidates=(
        "${FZF_KEY_BINDINGS:-}"
        "${commands[fzf]:A:h:h}/shell/key-bindings.zsh"
        /opt/homebrew/opt/fzf/shell/key-bindings.zsh
        /usr/local/opt/fzf/shell/key-bindings.zsh
        /usr/share/fzf/key-bindings.zsh
        /usr/share/doc/fzf/examples/key-bindings.zsh
        "$HOME/.fzf/shell/key-bindings.zsh"
      )
      for script in "${candidates[@]}"; do
        if [[ -r "$script" ]] && source "$script"; then
          typeset -g _dotfiles_fzf_loaded=1
          break
        fi
      done
    }
  fi
fi
