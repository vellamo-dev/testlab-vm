#!/usr/bin/env bash
# @file: fnc.format-elapsed.sh
# @brief: Formats a number of seconds as minutes and seconds.
# @description: Formats a number of seconds as minutes and seconds.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints seconds as "<minutes> min <seconds> s", with seconds zero padded.
# @arg: $1 - seconds.
# @exitcode: 0
# @stdout: the formatted time, for example "4 min 12 s".
format_elapsed() {
    local total_seconds
    total_seconds="${1}"
    printf '%d min %02d s\n' "$((total_seconds / 60))" "$((total_seconds % 60))"
}
