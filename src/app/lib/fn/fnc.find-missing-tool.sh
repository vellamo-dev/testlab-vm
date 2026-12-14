#!/usr/bin/env bash
# @file: fnc.find-missing-tool.sh
# @brief: Prints the first command that is not on PATH.
# @description: Prints the first command that is not on PATH.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the first of the given commands that is not on PATH.
# @arg: $@ - the command names to look for.
# @exitcode: 0 if one is missing (and printed), 1 if all are present.
# @stdout: the missing command name.
find_missing_tool() {
    local tool_name
    # Check each command in order and stop at the first one that is not found.
    for tool_name in "$@"; do
        if ! command -v "${tool_name}" >/dev/null 2>&1; then
            printf '%s\n' "${tool_name}"
            return 0
        fi
    done
    return 1
}
