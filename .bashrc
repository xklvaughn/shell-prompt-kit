# shellcheck shell=bash
# Interactive entry point: loads the modular prompt and installs the hook.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

PROMPT_HOME="${PROMPT_HOME:-${HOME}/.config/shell-prompt}"
export PROMPT_HOME

if [ -r "${PROMPT_HOME}/lib/prompt_core.sh" ]; then
    # shellcheck source=/dev/null
    . "${PROMPT_HOME}/lib/prompt_core.sh"
    prompt_bootstrap
    if [ -n "${PROMPT_COMMAND:-}" ]; then
        PROMPT_COMMAND="prompt_command_hook;${PROMPT_COMMAND}"
    else
        PROMPT_COMMAND="prompt_command_hook"
    fi
fi
