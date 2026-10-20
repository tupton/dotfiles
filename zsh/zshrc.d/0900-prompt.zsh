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

() {
    local formats="%b %c%u"
    zstyle ':vcs_info:git:*' formats "$formats%m "
    zstyle ':vcs_info:git:*' actionformats "${formats} %F{green}%a%f "
    zstyle ':vcs_info:git:*' stagedstr "%F{green}+%f"
    zstyle ':vcs_info:git:*' unstagedstr "%F{red}*%f"
    zstyle ':vcs_info:git:*' check-for-changes true
    zstyle ':vcs_info:git+set-message:*' hooks git-untracked git-aheadbehind git-remotebranch git-tagname

    # %i: identity, %b: bookmark/tracking groups, %m: files, %a: warnings.
    # Optional segments include their leading space. The functions below own
    # symbols and colors; these ordinary vcs_info formats own the layout.
    local jj_formats="%F{yellow}%i%f%b%m%a"
    zstyle ':vcs_info:jj:*' formats "$jj_formats"
    zstyle ':vcs_info:jj:*' actionformats "$jj_formats"
    zstyle ':vcs_info:jj:*' check-for-changes true
    zstyle ':vcs_info:jj+post-backend:*' hooks jj-format
}

function _jj_prompt_escape() {
    # Shell-safe collection alone is not prompt-safe. Keep repository text
    # literal during prompt expansion and don't allow terminal control bytes.
    REPLY=${${1//[[:cntrl:]]/?}//\%/%%}
}

function _jj_prompt_count() {
    local symbol=$1 lower=$2 exact=$3
    REPLY=''
    if [[ -z $exact ]]; then
        REPLY="${symbol}≥${lower}"
    elif (( exact )); then
        REPLY="${symbol}${exact}"
    fi
}

function _jj_prompt_contexts() {
    REPLY=''
    [[ -n ${user_data[contexts]} ]] || return 0
    local -a contexts=("${(@0)user_data[contexts]}") remotes groups
    [[ -n ${user_data[remotes]} ]] && remotes=("${(@0)user_data[remotes]}")
    local i=1 j k id name label tracking ahead behind conflict
    while (( i <= ${#contexts} )); do
        id=$contexts[i]
        local -a names=() labels=() parts=()
        conflict=0
        while (( i <= ${#contexts} )) && [[ $contexts[i] == "$id" ]]; do
            name=$contexts[i+1]
            names+=("$name")
            _jj_prompt_escape "$name"
            label="%F{cyan}${REPLY}%f"
            if [[ $contexts[i+2] == true ]]; then
                label+='%F{red}!%f'
                conflict=1
            fi
            labels+=("$label")
            (( i += 3 ))
        done
        label="${(j:,:)labels}"
        [[ $id != ${user_data[commit]} ]] && label="~$label"
        parts+=("$label")
        if (( ! conflict )); then
            (( ${user_data[work:$id]:-0} )) && parts+=("%F{magenta}↟${user_data[work:$id]}%f")
            for name in "${names[@]}"; do
                local -a matches=()
                for (( j = 1; j <= ${#remotes}; j += 8 )); do
                    [[ $remotes[j] == "$name" ]] && matches+=("$j")
                done
                if (( ! $#matches )); then
                    label=''
                    if (( $#names > 1 )); then
                        _jj_prompt_escape "$name"
                        label="$REPLY:"
                    fi
                    parts+=("%F{yellow}${label}local%f")
                fi
                for k in "${matches[@]}"; do
                    _jj_prompt_escape "$remotes[k+1]"
                    label=$REPLY
                    if (( $#names > 1 )); then
                        _jj_prompt_escape "$name"
                        label="$REPLY@$label"
                    fi
                    if [[ $remotes[k+2] == false ]]; then
                        parts+=("%F{yellow}${label}:deleted%f")
                    elif [[ $remotes[k+3] == true ]]; then
                        parts+=("%F{red}${label}:conflict%f")
                    else
                        _jj_prompt_count ↑ "$remotes[k+4]" "$remotes[k+5]"
                        ahead=$REPLY
                        _jj_prompt_count ↓ "$remotes[k+6]" "$remotes[k+7]"
                        behind=$REPLY
                        tracking="${ahead}${behind}"
                        [[ -n $tracking ]] && tracking="%F{magenta}${tracking}%f"
                        if (( $#matches > 1 || $#names > 1 )); then
                            tracking="%F{cyan}${label}%f${tracking:+:}${tracking}"
                        fi
                        [[ -n $tracking ]] && parts+=("$tracking")
                    fi
                done
            done
        fi
        groups+=("${(j: :)parts}")
    done
    REPLY="${(j: | :)groups}"
}

function _jj_prompt_files() {
    local -a parts
    (( ${user_data[changed]} )) && parts+=("%F{red}*${user_data[changed]}%f")
    (( ${user_data[untracked]} )) && parts+=('%F{yellow}?%f')
    REPLY="${(j: :)parts}"
}

function +vi-jj-format() {
    local REPLY
    if [[ -n ${user_data[error]} ]]; then
        hook_com[revision]='%F{red}jj!%f'
        return 0
    fi
    hook_com[revision]=${user_data[change]}
    [[ ${user_data[divergent]} == true ]] && hook_com[revision]+="/${user_data[commit_short]}"
    _jj_prompt_contexts
    hook_com[branch]="${REPLY:+ }${REPLY}"
    _jj_prompt_files
    hook_com[misc]="${REPLY:+ }${REPLY}"
    local -a warnings
    (( ${user_data[conflicts]} )) && warnings+=("!${user_data[conflicts]}")
    [[ ${user_data[divergent]} == true ]] && warnings+=(div)
    hook_com[action]=''
    (( $#warnings )) && hook_com[action]=" %F{red}${(j: :)warnings}%f"
    return 0
}

function +vi-git-untracked() {
    if [[ -n $(git ls-files --others --exclude-standard | sed q) ]]; then
        hook_com[unstaged]+="%F{yellow}?%f"
    fi
}

function +vi-git-aheadbehind() {
    local ahead behind branch_name
    local -a gitstatus

    branch_name=$(git symbolic-ref --short HEAD 2>/dev/null)

    # for git prior to 1.7
    # ahead=$(git rev-list origin/${branch_name}..HEAD | wc -l)
    ahead=${$(git rev-list ${branch_name}@{upstream}..HEAD 2>/dev/null | wc -l)// /}
    (($ahead)) && gitstatus+=("%B%F{magenta}↑${ahead}%f%b")

    # for git prior to 1.7
    # behind=$(git rev-list HEAD..origin/${branch_name} | wc -l)
    behind=${$(git rev-list HEAD..${branch_name}@{upstream} 2>/dev/null | wc -l)// /}
    (($behind)) && gitstatus+=("%F{magenta}↓${behind}%f")

    hook_com[misc]+=${(j::)gitstatus}
}

function +vi-git-remotebranch() {
    local remote branch_name

    # Are we on a remote-tracking branch?
    remote=${$(git rev-parse --verify HEAD@{upstream} --symbolic-full-name 2>/dev/null)/refs\/(remotes|heads)\//}
    branch_name=${$(git symbolic-ref --short HEAD 2>/dev/null)}

    hook_com[branch]="%F{cyan}${hook_com[branch]}%f"
    # Always show the remote
    #if [[ -n ${remote} ]] ; then
    # Only show the remote if it differs from the local
    if [[ -n ${remote} && ${remote#*/} != ${branch_name} ]]; then
        hook_com[branch]+="%B%F{red}→%f%b%B%F{cyan}${remote}%f%b"
    fi
}

function +vi-git-tagname() {
    local tag

    tag=$(git describe --tags --exact-match HEAD 2>/dev/null)
    [[ -n ${tag} ]] && hook_com[branch]="%B%F{red}${tag}%f%b"
}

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
