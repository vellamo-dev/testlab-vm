#!/usr/bin/env bash
# @file: fnc.private-env-file.sh
# @brief: Prints the path of the private settings file.
# @description: Prints the path of the private settings file.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the private settings file path: TESTLAB_VM_ENV_FILE when it is set, else .env in the project root (above src/).
# @exitcode: 0
# @stdout: the path.
private_env_file() {
    if [ -n "${TESTLAB_VM_ENV_FILE:-}" ]; then
        printf '%s\n' "${TESTLAB_VM_ENV_FILE}"
    else
        # The project root is three folders above the library home; resolve it so the path shown to the user is clean.
        CDPATH='' cd -P -- "${TESTLAB_VM_HOME}/../../.." && printf '%s/.env\n' "$(pwd -P)"
    fi
}
