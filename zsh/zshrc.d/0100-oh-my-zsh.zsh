export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
HYPHEN_INSENSITIVE=true
ENABLE_CORRECTION=true

# mise must precede plugins whose executable checks depend on its environment.
# F-Sy-H is loaded separately, after all repository and local widgets exist.
plugins=(mise git jj macos colored-man-pages zsh-better-npm-completion)
command -v fzf &>/dev/null && plugins+=(fzf-tab)
plugins+=(zsh-autosuggestions)

# Integration/plugin-list changes require a fresh shell. Personal fragments
# still reload; re-sourcing Oh My Zsh would reinstall hooks and widget wrappers.
if [[ -z ${_dotfiles_omz_loaded-} && -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh" && typeset -g _dotfiles_omz_loaded=1
elif [[ -n ${_dotfiles_omz_loaded-} ]] && (( ${+functions[_mise_hook]} )); then
    # PATH defaults were reapplied above. Refresh mise's environment without
    # reactivating it or moving its hooks.
    _mise_hook --force
fi
