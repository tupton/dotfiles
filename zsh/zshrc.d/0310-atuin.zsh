if command -v atuin &>/dev/null; then
  # Atuin replaces fzf's Ctrl-R in Insert and Emacs modes; Normal-mode Ctrl-R
  # stays with fzf.
  eval "$(atuin init zsh --disable-ai)"
  ZSH_AUTOSUGGEST_STRATEGY=(atuin history)
fi
