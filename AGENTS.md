# AGENTS.md

Instructions for AI agents working with this dotfiles repository.

## Repository Overview

This is a personal dotfiles collection for macOS/Linux. Configs are organized by tool in subdirectories (`zsh/`, `vim/`, `git/`, etc.) and installed via Makefile targets that copy files to `$HOME`.

## Quick Reference

| Task | Command |
|------|---------|
| Run all tests | `make test` |
| Test zsh/bash syntax | `make test-zsh` / `make test-bash` |
| Test zsh startup behavior | `make test-zsh-startup` |
| List all targets | `make list` |
| Install all defaults | `make install` |
| Install specific tool | `make install-<tool>` (e.g., `make install-git`) |

## Build & Test Requirements

### Dependencies for Testing
- **zsh** and **bash** - for syntax checking shell configs

### What Gets Tested
1. **Shell scripts** - Parsed with `zsh --no-exec` and `bash -n` for syntax errors
2. **Setup scripts** - All install/update scripts validated for shell syntax
3. **Zsh startup** - An isolated fixture home checks the load-order contracts between startup phases; stubs record when tools initialize instead of imitating them

Vim configs are not linted. Don't add vint back: it is unmaintained and broken on modern setuptools.

### CI
CircleCI runs `make test` against zsh 5.8.1 and 5.9. See `.circleci/config.yml`.

## Directory Structure

| Directory | Purpose |
|-----------|---------|
| `zsh/` | Zsh config, oh-my-zsh setup, modular configs in `zshrc.d/` |
| `bash/` | Bash config (bashrc, bash_profile) |
| `vim/` | Vim config with vim-plug, CoC.nvim plugins |
| `nvim/` | Neovim Lua config (Kickstart.nvim-based) |
| `git/` | Git config template, global ignore, and `git-*` scripts |
| `gh/` | GitHub CLI config |
| `tmux/` | tmux config and TPM installer |
| `herdr/` | Herdr multiplexer config |
| `claude/` | Claude Code settings installer, statusline and auto-mode helper scripts (`make install-claude`) |
| `opencode/` | OpenCode config (`make install-opencode`) |
| `macparakeet/` | Script that syncs MacParakeet prompt results into Obsidian, run by Hazel (`make install-macparakeet`) |
| `Karabiner-Elements/` | Keyboard remapping (goku edn format) |
| `tarsnap/` | Backup configuration (not installed by default) |
| `system/` | macOS system-level fixes |

## Code Style Guidelines

### Shell Scripts (zsh/bash)
- **Must parse cleanly** - `zsh --no-exec <file>` or `bash -n <file>`
- Scripts go in appropriate directory (`git/` for git extensions, `zsh/zshrc.d/` for modular zsh config)
- Git helper scripts use `git-<name>` naming convention (callable as `git <name>`)
- Use `#!/usr/bin/env zsh` or `#!/usr/bin/env bash` shebang
- Functions for reusable blocks in `zsh/zshrc.d/0200-functions.zsh`
- Aliases in `zsh/zshrc.d/0410-aliases.zsh`

### Zsh Specifics
- Modular configs use four-digit prefixes in `zsh/zshrc.d/` (sourced numerically, including Oh My Zsh)
- Keep dependency setup before integrations and highlighting last; preserve integrations' inherited bindings unless explicitly overriding them
- Configuration changes require a new shell; `reload!` is best-effort, with no reload-safety guards or tests
- Use `$HOME` instead of `~` for portability in quoted strings
- Check for command availability with `command -v <cmd> &>/dev/null` before using

#### Startup phases

The first two digits of a fragment's prefix identify its startup phase. The last two digits order files within that phase.

| Prefix | Phase | Responsibility |
|--------|-------|----------------|
| `00` | Foundation | Environment variables, executable PATH, and completion search paths |
| `01` | Framework | Oh My Zsh and plugin initialization, editor selection, and editing mode |
| `02` | Helpers | Reusable functions and Git helpers |
| `03` | Search integrations | fzf and Atuin initialization, with fzf before Atuin |
| `04` | Command preferences | Personal aliases, `ls` options, and colors |
| `05` | Terminal hooks | Herdr terminal and workspace naming hooks |
| `06` | Custom widgets | Git selectors and the sesh picker |
| `08` | VCS status | `vcs_info` adapters: Git hooks and the local jj backend, each with its formats |
| `09` | Finalization | Prompt setup, iTerm decoration, personal keys, local extensions, zoxide, and final highlighting |

These are load-order phases, not strict program categories. Dependencies determine placement. iTerm belongs in `09` because it decorates the prompt. Local extensions load before highlighting so their widgets are included. Prefix `07` is unused space for a future phase.

### Vim/Neovim
- **Vim** (`vim/vimrc`): Uses vim-plug
- **Neovim** (`nvim/init.lua`): Lua-based, Kickstart.nvim structure with the built-in `vim.pack` plugin manager (lockfile: `nvim/nvim-pack-lock.json`)
- Keep plugins organized by category with comments
- Use folding markers (`{{{` / `}}}`) for vim config sections

### Git Scripts
- Named `git-<action>` in `git/` directory
- Installed to `~/.local/bin/` for git subcommand access
- Many use fzf for interactive selection (see `git-fuzzy-*` scripts)
- Must parse with zsh

### General
- No trailing whitespace
- Match existing naming conventions
- Test changes with appropriate `make test-*` command
- Templated configs (like `git/gitconfig.template`) use `{PLACEHOLDER}` syntax

## Making Changes

### Adding a New Tool Config
1. Create directory: `<tool>/`
2. Add config files
3. Add Makefile target: `install-<tool>`
4. If applicable, add to `install` target dependencies
5. Add tests if shell scripts are involved

### Modifying Existing Configs
1. Read the existing file to understand structure
2. Make changes following existing patterns
3. Run relevant tests: `make test-<type>`
4. If git config, update template and regenerate with `git/setup`

### Adding Git Scripts
1. Create `git/git-<name>` with `#!/usr/bin/env zsh`
2. Make executable: `chmod +x git/git-<name>`
3. Run `make test-zsh` to verify syntax
4. Installed via `make install-git` to `~/.local/bin/`

### Adding Zsh Functions/Aliases
- Functions: Add to `zsh/zshrc.d/0200-functions.zsh`
- Aliases: Add to `zsh/zshrc.d/0410-aliases.zsh`
- Tool-specific: Create `zsh/zshrc.d/<four-digit-prefix>-<tool>.zsh` in dependency order using the [startup phases](#startup-phases)

## Common Patterns

### Checking Command Availability
```zsh
command -v nvim &>/dev/null && alias vim=nvim
```

### Cross-Platform Detection
```zsh
local uname=$(uname)
if [[ "$uname" == "Darwin" ]]; then
    # macOS
elif [[ "$uname" == "Linux" ]]; then
    # Linux
fi
```

### Path Manipulation (zsh)
```zsh
typeset -U path  # unique entries only
path=(/new/path "${path[@]}")
```

### Conditional Homebrew Integration
```zsh
if command -v brew &>/dev/null; then
    prefix="$(brew --prefix)"
    # use $prefix for paths
fi
```

## Warnings

- **Never commit secrets** - Git config uses templates with placeholders
- **Test before installing** - `make -n install` shows what will happen
- **Configs are copied, not linked** - Changes to installed files won't sync back
- **Zsh installation is a plain copy** - Matching destination files are overwritten; unrelated files remain. When renaming fragments, clean up the old installed names manually. Installed-only, unnumbered extensions load through `0970-local.zsh` before highlighting.
- **Some targets require sudo** - the tarsnap `configure-*` and `install-tarsnap-acts` targets (they write to `/Library/LaunchDaemons`, `/etc`, `/usr/local/etc`, `/var/root`)

## Agent skills

### Issue tracker

Issues and specs live in GitHub Issues for `tupton/dotfiles`. See `docs/agents/issue-tracker.md`.

### Triage labels

Use the five default canonical triage labels. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: root `GLOSSARY.md` and `docs/adr/`. Before exploring, read `docs/agents/domain.md`.
