# Ghostty and other terminals provide their own shell integration.
if [[ ${TERM_PROGRAM:-} == iTerm.app && -r "$HOME/.iterm2_shell_integration.zsh" ]]; then
    source "$HOME/.iterm2_shell_integration.zsh"
fi
