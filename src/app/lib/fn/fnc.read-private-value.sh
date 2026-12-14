#!/usr/bin/env bash
# @file: fnc.read-private-value.sh
# @brief: Reads one value from a private settings file.
# @description: Reads one value from a private settings file.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the value of one KEY=VALUE line in a private settings file. The file is parsed, never sourced or evaluated. Comments and blank lines are skipped, and an optional pair of single or double quotes around the value is removed.
# @arg: $1 - the settings file.
# @arg: $2 - the key name, for example QUAY_USERNAME.
# @exitcode: 0 if the key has a value, 1 if the file cannot be read or the key is missing or empty.
# @stdout: the value.
read_private_value() {
    local env_file key_name line value found
    env_file="${1}"
    key_name="${2}"
    found=
    [ -f "${env_file}" ] && [ -r "${env_file}" ] || return 1
    # Take the last KEY=VALUE line for this key; the value is kept literal.
    while IFS= read -r line || [ -n "${line}" ]; do
        line="${line%$'\r'}"
        if [[ "${line}" =~ ^[[:space:]]*${key_name}=(.*)[[:space:]]*$ ]]; then
            value="${BASH_REMATCH[1]}"
            # Drop trailing spaces and tabs, so quotes and the value come out clean.
            value="${value%"${value##*[![:space:]]}"}"
            case "${value}" in
                \"*\" | \'*\') value="${value:1:${#value}-2}" ;;
            esac
            found="${value}"
        fi
    done <"${env_file}"
    [ -n "${found}" ] || return 1
    printf '%s\n' "${found}"
}
