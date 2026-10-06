# Ghostty and other terminals provide their own shell integration.
if [[ ${TERM_PROGRAM:-} == iTerm.app && -z ${_dotfiles_iterm_loaded-} && -r "$HOME/.iterm2_shell_integration.zsh" ]]; then
    source "$HOME/.iterm2_shell_integration.zsh" && typeset -g _dotfiles_iterm_loaded=1
fi
