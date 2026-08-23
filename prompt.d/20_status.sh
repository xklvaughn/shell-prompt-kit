#!/usr/bin/env bash
# Exit status segment: flags the previous command when it failed.

prompt_segment_status() {
    local last_status="$1"
    local prefix color
    if [ "${last_status}" -eq 0 ]; then
        if [ "$(prompt_config_get status_show_zero false)" != "true" ]; then
            return 0
        fi
        color="$(prompt_color green)"
    else
        color="$(prompt_color red)"
    fi
    prefix="$(prompt_config_get status_prefix exit)"
    printf '%s%s:%s%s' \
        "${color}" \
        "${prefix}" \
        "${last_status}" \
        "$(prompt_color reset)"
}

prompt_register_segment status
