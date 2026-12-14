#!/usr/bin/env bash
# @file: fnc.check-private-settings.sh
# @brief: Checks that the private settings file holds QUAY_USERNAME and QUAY_TOKEN.
# @description: Checks that the private settings file holds QUAY_USERNAME and QUAY_TOKEN.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Checks that the private settings file exists and holds QUAY_USERNAME and QUAY_TOKEN. The values are never printed.
# @arg: $1 - the settings file.
# @exitcode: 0 if both values can be read, 2 otherwise.
# @stderr: the missing file or variable and a Fix line.
check_private_settings() {
    local env_file key_name
    env_file="${1}"
    if [ ! -f "${env_file}" ]; then
        print_error "private settings file not found: ${env_file}" "copy .env.example to .env in the project root and fill in QUAY_USERNAME and QUAY_TOKEN"
        return "$(exit_code environment)"
    fi
    # Check each required variable, so the message names the one that is missing.
    for key_name in QUAY_USERNAME QUAY_TOKEN; do
        if ! read_private_value "${env_file}" "${key_name}" >/dev/null; then
            print_error "${key_name} is missing or empty in ${env_file}" "add a line ${key_name}=<value> to ${env_file}"
            return "$(exit_code environment)"
        fi
    done
}
