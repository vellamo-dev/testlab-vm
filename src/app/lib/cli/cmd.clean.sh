#!/usr/bin/env bash
# @file: cmd.clean.sh
# @brief: Empties the project's artifacts folder, keeping artifacts/.gitkeep.
# @description: Empties the project's artifacts folder, keeping artifacts/.gitkeep.
# @source-dir: src/app/lib/cli
# @dest-dir: lib/cli
# @group: cli
# @category: command
# @json: no
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Removes everything inside artifacts/ except .gitkeep, and prints each removed item.
# @arg: $@ - --help shows the clean page; nothing else is accepted.
# @exitcode: 0 when done, 3 if something could not be removed, 4 on a usage error.
# @stdout: each removed item and a final line.
# @stderr: an error and a Fix line.
clean() {
    local first_argument removed_list entry_path
    first_argument="${1:-}"
    if [ "${first_argument}" = --help ]; then
        print_help_page clean || print_error "help page not found: clean" "reinstall testlab-vm"
        return 0
    fi
    if [ "$#" -gt 0 ]; then
        print_error "clean-artifacts takes no arguments: ${first_argument}" "run ./clean-artifacts --help"
        return "$(exit_code usage)"
    fi
    # Everything build and push write goes inside artifacts/, so empty it except the kept .gitkeep.
    if [ -d "${TESTLAB_VM_ARTIFACTS}" ]; then
        removed_list=$(find "${TESTLAB_VM_ARTIFACTS}" -mindepth 1 -maxdepth 1 ! -name .gitkeep -print -exec rm -rf {} +) || {
            print_error "cannot empty artifacts/" "check the permissions of artifacts/"
            return "$(exit_code failed)"
        }
        # Print what was removed, as paths relative to the project.
        while IFS= read -r entry_path; do
            [ -n "${entry_path}" ] || continue
            printf 'Removed: artifacts/%s\n' "${entry_path##*/}"
        done <<EOF_REMOVED
${removed_list}
EOF_REMOVED
    fi
    echo "Nothing left from image-build or image-push"
}

# Run the command when this file is executed directly, for example by ./clean-artifacts, and not when it is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    # shellcheck source=../core/fnc.run-command.sh
    source "$(dirname -- "${BASH_SOURCE[0]}")/../core/fnc.run-command.sh"
    run_command "${BASH_SOURCE[0]}" clean "$@"
fi
