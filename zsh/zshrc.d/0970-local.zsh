# Source installed-only, unnumbered extensions as a late override layer.
# Numbered fragments are already handled by the main loader.
# Source at top level: an extension's typeset declarations must stay global,
# just as they did in the original loader.
for _dotfiles_local_config in "$HOME"/.zshrc.d/*.zsh(N); do
    [[ -f "$_dotfiles_local_config" ]] || continue
    _dotfiles_local_name=${_dotfiles_local_config:t}
    [[ "$_dotfiles_local_name" == [0-9][0-9][0-9][0-9]-*.zsh ]] && continue
    source "$_dotfiles_local_config"
done
unset _dotfiles_local_config _dotfiles_local_name
