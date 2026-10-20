# Local vcs_info backend. Collection uses jj 0.46's templates; presentation lives
# in 0900-prompt.zsh. user_data is vcs_info's per-refresh, public hook interface.
# NUL record layouts:
#   contexts: commit, bookmark name, conflicted
#   remotes: bookmark name, remote, present, conflicted,
#            local-ahead lower/exact, local-behind lower/exact
# work:<commit> holds the revision count beyond each context target.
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
