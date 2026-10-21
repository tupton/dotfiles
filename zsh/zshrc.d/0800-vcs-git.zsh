# vcs_info's built-in Git backend, decorated by set-message hooks.
zstyle ':vcs_info:git:*' formats "%b %c%u%m "
zstyle ':vcs_info:git:*' actionformats "%b %c%u %F{green}%a%f "
zstyle ':vcs_info:git:*' stagedstr "%F{green}+%f"
zstyle ':vcs_info:git:*' unstagedstr "%F{red}*%f"
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git+set-message:*' hooks git-untracked git-aheadbehind git-remotebranch git-tagname

function +vi-git-untracked() {
    if [[ -n $(git ls-files --others --exclude-standard | sed q) ]]; then
        hook_com[unstaged]+="%F{yellow}?%f"
    fi
}

function +vi-git-aheadbehind() {
    local ahead behind branch_name
    local -a gitstatus

    branch_name=$(git symbolic-ref --short HEAD 2>/dev/null)

    ahead=${$(git rev-list ${branch_name}@{upstream}..HEAD 2>/dev/null | wc -l)// /}
    (($ahead)) && gitstatus+=("%B%F{magenta}↑${ahead}%f%b")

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
