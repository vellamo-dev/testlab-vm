#!/usr/bin/env bash
# @file: fnc.progress-line.sh
# @brief: Builds the install progress line from the install stage.
# @description: Builds the install progress line from the install stage.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Builds the progress line for an install stage: the stage text, the disk size once the installation writes to the disk, and the elapsed time. It keeps no state, so the caller decides how to show the line.
# @arg: $1 - the install stage as install_stage prints it, "<number>|<text>".
# @arg: $2 - the qcow2 disk file.
# @arg: $3 - seconds since the installer started.
# @exitcode: 0
# @stdout: the progress line.
progress_line() {
    local stage disk_file elapsed_seconds line disk_bytes
    stage="${1}"
    disk_file="${2}"
    elapsed_seconds="${3}"
    line="${stage#*|}"
    # The disk size is useful once the installation writes to the disk, and it is the qcow2 file size.
    if [ "${stage%%|*}" -ge 3 ] && [ -f "${disk_file}" ]; then
        disk_bytes=$(wc -c <"${disk_file}")
        line="${line}   disk $(format_size "$((disk_bytes))")"
    fi
    printf '%s   %s\n' "${line}" "$(format_elapsed "${elapsed_seconds}")"
}
