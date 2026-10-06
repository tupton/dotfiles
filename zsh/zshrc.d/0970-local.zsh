# Preserve installed-only extensions as a late override layer. Legacy managed
# names are deliberately inert, even when an old manual installation left them
# behind. Numbered fragments are already handled by the main loader.
# Source at top level: an extension's typeset declarations must stay global,
# just as they did in the original loader.
typeset -a _dotfiles_legacy_fragments=(aliases.zsh atuin.zsh bttf.zsh completion.zsh functions.zsh
    fzf.zsh git.zsh herdr.zsh iterm.zsh jj.zsh keys.zsh ls.zsh mise.zsh
    prompt.zsh ripgrep.zsh zoxide.zsh)
for _dotfiles_local_config in "$HOME"/.zshrc.d/*.zsh(N); do
    [[ -f "$_dotfiles_local_config" ]] || continue
    _dotfiles_local_name=${_dotfiles_local_config:t}
    [[ "$_dotfiles_local_name" == [0-9][0-9][0-9][0-9]-*.zsh ]] && continue
    (( ${_dotfiles_legacy_fragments[(Ie)$_dotfiles_local_name]} )) && continue
    source "$_dotfiles_local_config"
done
unset _dotfiles_legacy_fragments _dotfiles_local_config _dotfiles_local_name
