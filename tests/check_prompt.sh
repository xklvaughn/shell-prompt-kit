#!/usr/bin/env bash
# Offline checks: syntax, config parsing, and segment rendering.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
status=0

for file in "${ROOT}/.bashrc" "${ROOT}"/lib/*.sh "${ROOT}"/prompt.d/*.sh; do
    if ! bash -n "${file}"; then
        printf 'syntax error: %s\n' "${file}"
        status=1
    fi
done

python3 - "${ROOT}/config/prompt.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

required = ["color_mode", "separator", "prompt_char", "git_enabled", "git_branch_max"]
missing = [key for key in required if key not in data]
if missing:
    raise SystemExit("missing keys: " + ", ".join(missing))
if not str(data["git_branch_max"]).isdigit():
    raise SystemExit("git_branch_max must be numeric")
print("config ok")
PY

# shellcheck source=/dev/null
. "${ROOT}/lib/prompt_core.sh"
prompt_bootstrap

if [ -n "$(prompt_segment_status 0)" ]; then
    printf 'status segment should stay quiet on success\n'
    status=1
fi

if [ -z "$(prompt_segment_status 7)" ]; then
    printf 'status segment missing failure marker\n'
    status=1
fi

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

if ! (
    cd "${tmp}" || exit 1
    git init -q
    branch="$(prompt_segment_git 0)"
    case "${branch}" in
        *master*|*main*) exit 0 ;;
        *) printf 'git segment output: %s\n' "${branch}"; exit 1 ;;
    esac
); then
    status=1
fi

if [ "${status}" -ne 0 ]; then
    printf 'checks failed\n'
    exit 1
fi

printf 'all checks passed\n'
