# Source any non-numbered (not tracked in this repo) files in zshrc.d
for _dotfiles_local_config in "$HOME"/.zshrc.d/*.zsh(N); do
    [[ -f "$_dotfiles_local_config" ]] || continue
    _dotfiles_local_name=${_dotfiles_local_config:t}
    [[ "$_dotfiles_local_name" == [0-9][0-9][0-9][0-9]-*.zsh ]] && continue
    source "$_dotfiles_local_config"
done
unset _dotfiles_local_config _dotfiles_local_name
