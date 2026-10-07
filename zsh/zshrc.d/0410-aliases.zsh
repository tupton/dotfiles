# Best-effort only; start a new shell after config changes to avoid broken hooks or widgets.
alias reload!="source \"$HOME\"/.zshrc"

[[ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]] && alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"

command -v nvim &>/dev/null && alias vim=nvim

command -v rg &>/dev/null && alias hl="rg --no-config --passthru"

command -v opencode &>/dev/null && alias oc="opencode"
