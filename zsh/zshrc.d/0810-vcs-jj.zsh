# Local vcs_info backend for jj. Collection uses jj 0.46's templates and fills
# user_data; +vi-jj-format turns user_data into the displayed segments.
#
#   abcd ~feature ↟2 ↑1↓1 *3 ?
#
# Change ID, then ancestor bookmark context (no ~ when on @), revisions beyond
# it, local ahead/behind its tracked remote, changed paths, untracked presence.
# Warnings: !N conflicted files, div divergence, ! conflicted bookmark.
# Failed collection shows jj!.
#
# user_data NUL record layouts:
#   contexts: commit, bookmark name, conflicted
#   remotes: bookmark name, remote, present, conflicted,
#            local-ahead lower/exact, local-behind lower/exact
# work:<commit> holds the revision count beyond each context target.

# %i: identity, %b: bookmark/tracking groups, %m: files, %a: warnings.
# Optional segments include their leading space. The functions below own
# symbols and colors; these ordinary vcs_info formats own the layout.
zstyle ':vcs_info:jj:*' formats "%F{yellow}%i%f%b%m%a"
zstyle ':vcs_info:jj:*' actionformats "%F{yellow}%i%f%b%m%a"
zstyle ':vcs_info:jj:*' check-for-changes true
zstyle ':vcs_info:jj+post-backend:*' hooks jj-format

function VCS_INFO_detect_jj() {
    [[ $1 == --flavours ]] && return 1
    # Detect the workspace even without jj installed, so a failure cannot fall
    # through to Git in a colocated repository.
    vcs_comm[detect_need_file]=working_copy
    VCS_INFO_bydir_detect .jj
}

function _jj_vcs_query() {
    local output
    output=$(command "${vcs_comm[cmd]}" --no-pager --color=never "$@" 2>/dev/null) || return 1
    # Fixed-width NUL records, never evaluated as shell code. Preserve empty
    # fields, discarding only the final record terminator.
    reply=("${(@0)output}")
    [[ -z $reply[-1] ]] && reply[-1]=()
    return 0
}

function _jj_vcs_collect() {
    VCS_INFO_check_com "${vcs_comm[cmd]}" || return 1
    local -a reply snapshot=(--ignore-working-copy)
    zstyle -t ":vcs_info:${vcs}:${usercontext}:${rrn}" check-for-changes && snapshot=()

    # status is the only CLI source of untracked presence. Embed structured @
    # metadata in its summary, sharing its one snapshot instead of querying @
    # separately. Parent summaries are deliberately empty.
    local template='if(current_working_copy,
        "\0" ++ change_id.shortest().prefix() ++
        "\0" ++ commit_id ++
        "\0" ++ if(divergent, commit_id.shortest().prefix(), "") ++
        "\0" ++ empty ++ "\0" ++ parents.len() ++ "\0" ++ divergent ++
        "\0" ++ self.diff().files().map(|f| f.status_char()).join("") ++
        "\0" ++ conflicted_files.len() ++ "\0")'
    _jj_vcs_query status "${snapshot[@]}" --config "templates.commit_summary=$template" || return 1
    (( $#reply == 10 )) || return 1
    [[ -n $reply[2] && $reply[3] == [0-9a-f]## && $reply[9] == <-> ]] || return 1
    user_data[change]=$reply[2]
    user_data[commit]=$reply[3]
    user_data[commit_short]=$reply[4]
    user_data[empty]=$reply[5]
    user_data[parents]=$reply[6]
    user_data[divergent]=$reply[7]
    user_data[conflicts]=$reply[9]
    user_data[untracked]=0
    # Human output, not porcelain: intentionally presence-only. Directory
    # collapsing prevents exact counts; unusual filenames can spoof headings.
    [[ $reply[1] == *$'\nUntracked paths:\n'* ]] && user_data[untracked]=1
    local statuses=$reply[8] kind
    [[ -z ${statuses//[MADRC]/} ]] || return 1
    user_data[changed]=${#statuses}
    for kind in M A D R C; do
        user_data[$kind]=${#${statuses//[^$kind]/}}
    done

    # These are ancestry-maximal bookmark targets, not timestamp-ordered or
    # minimum-distance guesses. Each target can carry several bookmark names.
    _jj_vcs_query --ignore-working-copy --at-op=@ log -G \
        -r "heads(::${user_data[commit]} & bookmarks())" -T '
        local_bookmarks.map(|b| commit_id ++ "\0" ++ b.name() ++ "\0" ++
            b.conflict() ++ "\0").join("")' || return 1
    (( $#reply % 3 == 0 )) || return 1
    user_data[contexts]="${(pj:\0:)reply}"
    local -Ua names targets
    local i id
    for (( i = 1; i <= ${#reply}; i += 3 )); do
        id=$reply[i]
        targets+=("$id")
        names+=("exact:$reply[i+1]")
        [[ $reply[i+2] == true ]] && user_data[conflict:$id]=1
    done
    (( $#names )) || return 0

    # Limit tracking work to the displayed names. bookmark list also exposes
    # absent remote targets, which commit-level remote_bookmarks() cannot do.
    _jj_vcs_query --ignore-working-copy --at-op=@ bookmark list --tracked -T '
        if(remote && remote != "git",
            name ++ "\0" ++ remote ++ "\0" ++ present ++ "\0" ++ conflict ++ "\0" ++
            if(present && !conflict && tracking_present,
                tracking_behind_count.lower() ++ "\0" ++ tracking_behind_count.exact() ++ "\0" ++
                tracking_ahead_count.lower() ++ "\0" ++ tracking_ahead_count.exact(),
                "\0\0\0") ++ "\0")' -- "${names[@]}" || return 1
    (( $#reply % 8 == 0 )) || return 1
    user_data[remotes]="${(pj:\0:)reply}"

    for id in "${targets[@]}"; do
        user_data[work:$id]=0
        [[ $id == ${user_data[commit]} || -n ${user_data[conflict:$id]} ]] && continue
        _jj_vcs_query --ignore-working-copy --at-op=@ log \
            -r "$id..${user_data[commit]}" --count || return 1
        [[ $reply[1] == <-> ]] || return 1
        local count=$reply[1]
        # Ordinary jj new does not add content. This costs no extra query.
        [[ ${user_data[empty]} == true && ${user_data[parents]} == 1 ]] && (( count-- ))
        user_data[work:$id]=$count
    done
    return 0
}

function VCS_INFO_get_data_jj() {
    _jj_vcs_collect || user_data=(error 1)
    VCS_INFO_formats '' '' "${vcs_comm[basedir]}" '' '' "${user_data[change]}" ''
}

function _jj_vcs_escape() {
    # Shell-safe collection alone is not prompt-safe. Keep repository text
    # literal during prompt expansion and don't allow terminal control bytes.
    REPLY=${${1//[[:cntrl:]]/?}//\%/%%}
}

function _jj_vcs_format_count() {
    local symbol=$1 lower=$2 exact=$3
    REPLY=''
    if [[ -z $exact ]]; then
        REPLY="${symbol}≥${lower}"
    elif (( exact )); then
        REPLY="${symbol}${exact}"
    fi
}

function _jj_vcs_format_contexts() {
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
            _jj_vcs_escape "$name"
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
                        _jj_vcs_escape "$name"
                        label="$REPLY:"
                    fi
                    parts+=("%F{yellow}${label}local%f")
                fi
                for k in "${matches[@]}"; do
                    _jj_vcs_escape "$remotes[k+1]"
                    label=$REPLY
                    if (( $#names > 1 )); then
                        _jj_vcs_escape "$name"
                        label="$REPLY@$label"
                    fi
                    if [[ $remotes[k+2] == false ]]; then
                        parts+=("%F{yellow}${label}:deleted%f")
                    elif [[ $remotes[k+3] == true ]]; then
                        parts+=("%F{red}${label}:conflict%f")
                    else
                        _jj_vcs_format_count ↑ "$remotes[k+4]" "$remotes[k+5]"
                        ahead=$REPLY
                        _jj_vcs_format_count ↓ "$remotes[k+6]" "$remotes[k+7]"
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

function _jj_vcs_format_files() {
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
    _jj_vcs_format_contexts
    hook_com[branch]="${REPLY:+ }${REPLY}"
    _jj_vcs_format_files
    hook_com[misc]="${REPLY:+ }${REPLY}"
    local -a warnings
    (( ${user_data[conflicts]} )) && warnings+=("!${user_data[conflicts]}")
    [[ ${user_data[divergent]} == true ]] && warnings+=(div)
    hook_com[action]=''
    (( $#warnings )) && hook_com[action]=" %F{red}${(j: :)warnings}%f"
    return 0
}
