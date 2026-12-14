#!/usr/bin/env bash
# @file: fnc.exit-code.sh
# @brief: Maps a named testlab-vm exit status to its numeric code.
# @description: Maps a named testlab-vm exit status to its numeric code.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the numeric exit code for a named status.
# @arg: $1 - pass, environment, failed or usage.
# @exitcode: 0 if the name is known, 1 otherwise.
# @stdout: the number: 0, 2, 3 or 4.
exit_code() {
    local status_name
    status_name="${1}"
    case "${status_name}" in
        pass) printf '%s\n' 0 ;;
        environment) printf '%s\n' 2 ;;
        failed) printf '%s\n' 3 ;;
        usage) printf '%s\n' 4 ;;
        *) return 1 ;;
    esac
    return 0
}
