# shell-prompt-kit

A modular bash prompt built from small segment files. Each segment prints one
piece of the prompt, and a `PROMPT_COMMAND` hook reassembles `PS1` after every
command so the git branch and the last exit code stay current.

## How it fits together

- `.bashrc` sources `lib/prompt_core.sh` and installs the hook.
- `lib/prompt_core.sh` reads `config/prompt.toml` and loads `prompt.d/*.sh`.
- `prompt.d/10_git.sh` renders the branch, truncated to `git_branch_max`.
- `prompt.d/20_status.sh` renders the previous exit code.

## Behaviour

- Branch names longer than `git_branch_max` are cut and suffixed with `..`.
- A dirty worktree adds `*` after the branch; untracked files are ignored.
- The status segment stays silent on success unless `status_show_zero` is `"true"`.
- Colours are skipped when `TERM` is `dumb` or `color_mode` is `"never"`.

## Configuration

```toml
color_mode = "auto"
separator = " "
prompt_char = "$ "
git_enabled = "true"
git_branch_max = "24"
git_show_dirty = "true"
status_show_zero = "false"
status_prefix = "exit"
```

Point `PROMPT_CONFIG` at another file to override the defaults.

## Usage

```sh
cp -r lib prompt.d config ~/.config/shell-prompt/
cat .bashrc >> ~/.bashrc
```

## Caveats

- Requires bash 4.3 or newer for associative arrays.
- A sourced segment file must define `prompt_segment_<name>` and register it.
- Only the git and status segments ship today.

## Tests

```sh
bash tests/check_prompt.sh
```
