# %                - the escape character
# %f%k%b           - resets coloring/bolding
# %F{COLOR}        - sets a color
# %B%F{COLOR}      - sets a bold color (solarized uses some of these for grays)

# %n               - user
# @                - literal @
# %m               - short hostname
# %~               - path (truncated when in home dir)
# %E               - clear till end of line
# %(?.$1.$2)       - $1 if exit code was successful, $2 if not
# %(!.$1.$2)       - $1 if root, $2 if normal user

# SSH_CONNECTION doesn't change during a session, so evaluate once at startup
if [[ -n "$SSH_CONNECTION" ]]; then
    _user_name="%F{yellow}%n%f%F{gray}@%f%F{blue}%m%f "
else
    _user_name=""
fi

function __compact_path() {
    if command -v compact-path &>/dev/null; then
        local pwd="${PWD/#$HOME/~}"
        compact-path --trigger=20 "$pwd"
    else
        echo "%~"
    fi
}

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
zstyle ':vcs_info:*' enable jj git

add-zsh-hook precmd vcs_info

# Runs after vcs_info; pre-computes prompt segments to avoid subshells at render time
function _prompt_precmd() {
    local char="○"
    [[ -n $vcs_info_msg_0_ ]] && char="±"
    _prompt_char="%(1j.%{%F{magenta}%}.%{%F{cyan}%})${char}%f "
    _prompt_path=$(__compact_path)
    _vcs_info=""
    if [[ -n $vcs_info_msg_0_ ]]; then
        _vcs_info=" ${vcs_info_msg_0_}"
        [[ -n $vcs_info_msg_1_ ]] && _vcs_info+=" ${vcs_info_msg_1_}"
    fi
}
add-zsh-hook precmd _prompt_precmd

prompt_leader='%(?.%F{blue}.%F{red})%(!.#.❯)%f '

__prompt='${_prompt_char}${_user_name}%B%F{green}${_prompt_path}%f%b${_vcs_info}%E
${prompt_leader}'

function prompt_simple() {
    typeset -g _dotfiles_prompt_mode=simple
    PROMPT=$prompt_leader
}

function prompt_reset() {
    typeset -g _dotfiles_prompt_mode=full
    PROMPT=$__prompt
}

# Terminal integrations decorate PROMPT, so track the selected mode separately.
function prompt!() {
    if [[ ${_dotfiles_prompt_mode:-full} == full ]]; then
        prompt_simple
    else
        prompt_reset
    fi
}

prompt_reset
