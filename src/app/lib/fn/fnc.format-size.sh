#!/usr/bin/env bash
# @file: fnc.format-size.sh
# @brief: Formats a byte count as megabytes or gigabytes.
# @description: Formats a byte count as megabytes or gigabytes.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints a byte count as megabytes below 1 GB, otherwise as gigabytes with one decimal.
# @arg: $1 - bytes.
# @exitcode: 0
# @stdout: the formatted size, for example "212 MB" or "1.4 GB".
format_size() {
    local byte_count tenths
    byte_count="${1}"
    if [ "${byte_count}" -lt 1000000000 ]; then
        printf '%d MB\n' "$((byte_count / 1000000))"
    else
        # Round to one decimal by working in tenths of a gigabyte.
        tenths=$(((byte_count + 50000000) / 100000000))
        printf '%d.%d GB\n' "$((tenths / 10))" "$((tenths % 10))"
    fi
}
