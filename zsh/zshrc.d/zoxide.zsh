if command -v zoxide &>/dev/null && [[ -z ${_dotfiles_zoxide_loaded-} ]]; then
  if _dotfiles_zoxide_init="$(zoxide init zsh)" && eval "$_dotfiles_zoxide_init"; then
    typeset -g _dotfiles_zoxide_loaded=1
  fi
  unset _dotfiles_zoxide_init
fi
