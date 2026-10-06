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
    # Redefining the function refreshes its behavior without discarding widget
    # wrappers installed by highlighting/autosuggestions.
    (( ${+widgets[fzf-g$c-widget]} )) || zle -N "fzf-g$c-widget"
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
