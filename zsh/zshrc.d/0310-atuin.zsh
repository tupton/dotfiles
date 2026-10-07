if command -v atuin &>/dev/null; then
  eval "$(atuin init zsh --disable-ai)"
  ZSH_AUTOSUGGEST_STRATEGY=(atuin history)
fi
