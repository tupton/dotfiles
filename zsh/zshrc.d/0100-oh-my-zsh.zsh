export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
HYPHEN_INSENSITIVE=true
ENABLE_CORRECTION=true

# mise must precede plugins whose executable checks depend on its environment.
# F-Sy-H is loaded separately, after all repository and local widgets exist.
plugins=(mise git jj macos colored-man-pages zsh-better-npm-completion fzf-tab zsh-autosuggestions)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
fi
