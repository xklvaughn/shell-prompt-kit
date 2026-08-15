#!/usr/bin/env bash
# git branch segment: short branch name, optional dirty marker.

prompt_git_branch() {
    if ! command -v git >/dev/null 2>&1; then
        return 0
    fi
    local branch
    branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)"
    if [ -z "${branch}" ]; then
        branch="$(git rev-parse --short HEAD 2>/dev/null)"
    fi
    if [ -z "${branch}" ]; then
        return 0
    fi
    printf '%s' "${branch}"
}

prompt_git_dirty() {
    if ! command -v git >/dev/null 2>&1; then
        return 0
    fi
    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        return 0
    fi
    if [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ]; then
        printf '*'
    fi
}

prompt_git_truncate() {
    local branch="$1"
    local max="$2"
    if [ "${#branch}" -le "${max}" ]; then
        printf '%s' "${branch}"
        return 0
    fi
    printf '%s..' "${branch:0:max-2}"
}

prompt_segment_git() {
    if [ "$(prompt_config_get git_enabled true)" != "true" ]; then
        return 0
    fi
    local branch max dirty prefix suffix
    branch="$(prompt_git_branch)"
    if [ -z "${branch}" ]; then
        return 0
    fi
    max="$(prompt_config_get git_branch_max 24)"
    branch="$(prompt_git_truncate "${branch}" "${max}")"
    dirty=""
    if [ "$(prompt_config_get git_show_dirty true)" = "true" ]; then
        dirty="$(prompt_git_dirty)"
    fi
    prefix="$(prompt_config_get git_prefix '(')"
    suffix="$(prompt_config_get git_suffix ')')"
    printf '%s%s%s%s%s' \
        "$(prompt_color cyan)" \
        "${prefix}" \
        "${branch}${dirty}" \
        "${suffix}" \
        "$(prompt_color reset)"
}

prompt_register_segment git
