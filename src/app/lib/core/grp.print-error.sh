#!/usr/bin/env bash
# @file: grp.print-error.sh
# @brief: Prints an error with a Fix line on stderr.
# @description: Prints an error with a Fix line on stderr.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints an error and a Fix line on stderr.
# @arg: $1 - what went wrong.
# @arg: $2 - what to do about it.
# @exitcode: 0
# @stderr: the error line and the Fix line.
print_error() {
    local message fix
    message="${1}"
    fix="${2}"
    printf 'testlab-vm: %s\ntestlab-vm: Fix: %s\n' "${message}" "${fix}" >&2
    return 0
}

# @description: Prints the error for a command that is not installed.
# @arg: $1 - the command name.
# @arg: $2 - how to get it.
# @exitcode: 0
# @stderr: the error line and the Fix line.
print_error_tool() {
    local tool_name fix
    tool_name="${1}"
    fix="${2}"
    print_error "${tool_name} not found" "${fix}"
}
