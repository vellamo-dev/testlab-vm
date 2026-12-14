#!/usr/bin/env bash
# @file: fnc.run-command.sh
# @brief: Starts the library for a command file that is run directly, then runs its command.
# @description: Starts the library for a command file that is run directly, then runs its command.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Finds the library home from the command file's folder, loads the library and runs the command. Ends the process with the command's exit code.
# @arg: $1 - the path of the command file being run (BASH_SOURCE of the caller).
# @arg: $2 - the command function to run, for example build.
# @arg: $@ - the command's arguments.
# @exitcode: the command's exit code, or 3 if the library home cannot be found.
# @stderr: an error line when the library home cannot be found.
run_command() {
    local command_file command_name exit_code
    command_file="${1}"
    command_name="${2}"
    shift 2
    TESTLAB_VM_HOME=$(CDPATH='' cd -P -- "$(dirname -- "${command_file}")/.." 2>/dev/null && pwd -P) || {
        echo "testlab-vm: library not found next to ${command_file}" >&2
        exit 3
    }
    export TESTLAB_VM_HOME
    # Everything build and push write goes under the project's artifacts folder, never outside the project.
    TESTLAB_VM_ARTIFACTS=$(CDPATH='' cd -P -- "${TESTLAB_VM_HOME}/../../.." && pwd -P)/artifacts || exit 3
    export TESTLAB_VM_ARTIFACTS

    set -euo pipefail
    # C locale keeps later parsing of command output independent of the user's language.
    export LC_ALL=C

    # shellcheck source=fnc.load-library.sh
    # shellcheck disable=SC1091 # path is built from the resolved library home
    source "${TESTLAB_VM_HOME}/core/fnc.load-library.sh"
    load_library "${TESTLAB_VM_HOME}"
    # Temporary folders under artifacts/work are removed however the command ends, also on Ctrl-C.
    trap 'remove_work_dirs' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    exit_code=0
    # Capture the command's exit code so the process ends with it, not with a set -e exit.
    "${command_name}" "$@" || exit_code=$?
    exit "${exit_code}"
}
