if command -v atuin &>/dev/null; then
  # Initialization installs hooks and widgets; don't repeat it on reload!.
  if [[ -z ${_dotfiles_atuin_loaded-} ]]; then
    if _dotfiles_atuin_init="$(atuin init zsh --disable-ai)" && eval "$_dotfiles_atuin_init"; then
      typeset -g _dotfiles_atuin_loaded=1
    fi
    unset _dotfiles_atuin_init
  fi

  # Atuin's initializer prepends itself to this list. Own the final policy so
  # reloading cannot accumulate duplicate strategies.
  ZSH_AUTOSUGGEST_STRATEGY=(atuin history)
fi
