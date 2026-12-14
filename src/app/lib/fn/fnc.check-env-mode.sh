#!/usr/bin/env bash
# @file: fnc.check-env-mode.sh
# @brief: Warns when other users can open the private settings file.
# @description: Warns when other users can open the private settings file.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Warns when the private settings file can be read or written by group or others; the caller continues.
# @arg: $1 - the settings file.
# @exitcode: 0
# @stderr: a warning and a Fix line when other users can open the file.
check_env_mode() {
    local env_file file_mode
    env_file="${1}"
    # GNU stat on Linux first: GNU stat -f means file system and would print its details, while BSD stat on macOS rejects -c and prints nothing.
    file_mode=$(stat -c %a "${env_file}" 2>/dev/null || stat -f %Lp "${env_file}" 2>/dev/null) || return 0
    [ "$((8#${file_mode} & 8#066))" -eq 0 ] || print_error "warning: ${env_file} can be read or changed by other users" "run chmod 600 ${env_file}"
    return 0
}
