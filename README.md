# Dotfiles

[![CircleCI Build Status](https://dl.circleci.com/status-badge/img/gh/tupton/dotfiles/tree/main.svg?style=svg)](https://dl.circleci.com/status-badge/redirect/gh/tupton/dotfiles/tree/main)

A collection of config files that I use.

## Installation

Installing will overwrite anything in the way. Run `make -n` first. If you are happy with that output, you can test the dotfile environment with


    TMP=$(mktemp -d -t HOME); HOME=$TMP make install && ls -al $TMP && unset TMP

Install common, cross-platform dotfiles to `$HOME` with

    make install

Install individual dotfiles with, e.g.

    make install-git

or

    make install-vim-config

and so forth.

Look at the `Makefile` to see which dotfiles are installed by default and which require running a separate task. For example, tarsnap configs only really apply to my local machine, so they are not installed by default.

Use `make list` to see a list of all targets, including the test targets and any auxiliary helper targets. More on test targets follows.

## Zsh configuration

The files in `zsh/zshrc.d/` use four-digit prefixes to set startup order. See [Zsh startup phases](AGENTS.md#startup-phases) for the group names and placement rules.

### jj prompt

The local `vcs_info` backend in [`0220-jj.zsh`](zsh/zshrc.d/0220-jj.zsh) collects raw data using jj 0.46's CLI. It replaces the external `zsh-jj` backend, without changing Oh My Zsh's jj aliases or completions.

The default display looks like this:

```text
abcd ~feature ↟2 ↑1↓1 *3 ?
```

| Segment | Meaning |
|---------|---------|
| `abcd` | Shortest change ID, using jj's prefix settings. Divergence adds a distinguishing commit ID. |
| `~feature` | Ancestor bookmark context. A bookmark directly on `@` has no `~`. |
| `↟2` | Revisions beyond the context bookmark, excluding an empty, single-parent `@`. |
| `↑1↓1` | Local bookmark ahead of and behind its tracked remote's last-seen position. |
| `*3` | Changed tracked paths in the current change, including additions and deletions. |
| `?` | Untracked presence, excluding ignored files and files successfully auto-tracked by jj. |

Zero counters disappear. Multiple bookmark names on one target share a group. Merges can produce several ancestry-maximal context targets, separated by ` | `. Multiple tracking relationships have labels; `@git` is excluded.

Warnings use `!N` for conflicted files, `div` for a divergent current change, and `!` on conflicted bookmark names. Tracking states use `local` for no tracked relationship, `deleted` for an absent remote target, and `conflict` for a conflicted remote target. Count bounds appear as `≥N`, never as exact counts. Failed collection shows `jj!`, without stale counts or Git fallback.

Formatting lives in [`0900-prompt.zsh`](zsh/zshrc.d/0900-prompt.zsh). The jj `formats` and `actionformats` styles arrange `%i` for identity, `%b` for bookmark and tracking groups, `%m` for files, and `%a` for warnings. Optional segments include their leading space. The `_jj_prompt_*` functions choose symbols, colors, and zero suppression. For example, `_jj_prompt_files` controls the red `*N` and yellow `?`. Raw `M`, `A`, `D`, `R`, and `C` counts remain available through `user_data`.

Each refresh is synchronous, with at most one snapshotting `jj status` call. Subsequent queries are read-only; the prompt never fetches. One unconflicted inherited context uses four jj processes; no bookmark context uses two. Disabling the jj `check-for-changes` style reads the last snapshot and cannot detect untracked files.

Untracked presence depends on jj's human-readable `Untracked paths:` heading. This is version-sensitive, and unusual filenames can spoof the heading. Directory collapsing prevents accurate file counts, so the prompt deliberately shows only `?`.

## Tests

There is a `test` target in the Makefile. Not everything is tested, but I've attempted to verify the files that can be tested. If you know of a way to verify or test other dotfiles, please open an issue or let me know.

- All `zsh` and `bash` config files and scripts are parsed by their respective shells. This includes all the `zsh` installation script helpers.
- `make test-jj-prompt` checks formatting with zsh. When jj is installed, it also checks collection in temporary repositories with local remotes and no network access.

You need `bash` and `zsh` installed to check the syntax of some installation files. Presumably, if you are using these dotfiles, you have at least those two shells installed.

## Inspiration and Thanks

<https://sanctum.geek.nz/cgit/dotfiles.git/about/> - Makefile and overall project structure

<https://github.com/holman/dotfiles> - Interactive, templated gitconfig
