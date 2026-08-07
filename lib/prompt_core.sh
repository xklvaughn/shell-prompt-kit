#!/usr/bin/env bash
# Core prompt assembly: config loading, colour helpers, segment registry.

PROMPT_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPT_ROOT="$(cd "${PROMPT_LIB_DIR}/.." && pwd)"
PROMPT_CONFIG="${PROMPT_CONFIG:-${PROMPT_ROOT}/config/prompt.toml}"

declare -a PROMPT_SEGMENTS=()
declare -A PROMPT_VALUES=()

prompt_config_get() {
    local key="$1"
    local fallback="${2:-}"
    local value="${PROMPT_VALUES[${key}]:-}"
    if [ -z "${value}" ]; then
        printf '%s' "${fallback}"
        return 0
    fi
    printf '%s' "${value}"
}

prompt_config_load() {
    local file="${1:-${PROMPT_CONFIG}}"
    local line key value
    PROMPT_VALUES=()
    if [ ! -r "${file}" ]; then
        return 0
    fi
    while IFS= read -r line || [ -n "${line}" ]; do
        line="${line%%#*}"
        case "${line}" in
            *=*) ;;
            *) continue ;;
        esac
        key="${line%%=*}"
        value="${line#*=}"
        key="${key//[[:space:]]/}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"
        value="${value%\"}"
        value="${value#\"}"
        if [ -n "${key}" ]; then
            PROMPT_VALUES["${key}"]="${value}"
        fi
    done < "${file}"
    return 0
}

prompt_color_enabled() {
    case "$(prompt_config_get color_mode auto)" in
        never)
            return 1
            ;;
        always)
            return 0
            ;;
        *)
            ;;
    esac
    if [ -z "${PS1+x}" ]; then
        return 1
    fi
    [ "${TERM:-dumb}" != "dumb" ]
}

prompt_color() {
    local name="$1"
    if ! prompt_color_enabled; then
        return 0
    fi
    case "${name}" in
        reset) printf '\001\033[0m\002' ;;
        green) printf '\001\033[32m\002' ;;
        red) printf '\001\033[31m\002' ;;
        cyan) printf '\001\033[36m\002' ;;
        yellow) printf '\001\033[33m\002' ;;
        *) ;;
    esac
}

prompt_register_segment() {
    local name="$1"
    if [ -n "${name}" ]; then
        PROMPT_SEGMENTS+=("${name}")
    fi
}

prompt_load_segments() {
    local dir="${PROMPT_ROOT}/prompt.d"
    local file
    PROMPT_SEGMENTS=()
    if [ ! -d "${dir}" ]; then
        return 0
    fi
    for file in "${dir}"/*.sh; do
        if [ ! -r "${file}" ]; then
            continue
        fi
        # shellcheck source=/dev/null
        . "${file}"
    done
    return 0
}

prompt_render() {
    local last_status="$1"
    local name piece out=""
    for name in "${PROMPT_SEGMENTS[@]}"; do
        piece="$(prompt_segment_"${name}" "${last_status}" 2>/dev/null)"
        if [ -n "${piece}" ]; then
            if [ -n "${out}" ]; then
                out+="$(prompt_config_get separator ' ')"
            fi
            out+="${piece}"
        fi
    done
    out+="$(prompt_config_get separator ' ')"
    out+="$(prompt_config_get prompt_char '$ ')"
    printf '%s' "${out}"
}

prompt_command_hook() {
    local last_status="$?"
    PS1="$(prompt_render "${last_status}")"
    return "${last_status}"
}

prompt_bootstrap() {
    prompt_config_load "${PROMPT_CONFIG}"
    prompt_load_segments
}
