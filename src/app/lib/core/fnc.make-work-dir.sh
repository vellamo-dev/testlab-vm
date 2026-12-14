#!/usr/bin/env bash
# @file: fnc.make-work-dir.sh
# @brief: Creates a temporary folder under the project's artifacts/work folder.
# @description: Creates a temporary folder under the project's artifacts/work folder.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Creates artifacts/work/<name>.XXXXXX inside the project and prints its path. Nothing is created outside the project. The folder is recorded, so remove_work_dirs can remove it when the command ends or is stopped.
# @arg: $1 - a short name for the folder, for example kickstart or login.
# @exitcode: 0 if the folder was created, 1 otherwise.
# @stdout: the folder path.
make_work_dir() {
    local work_name work_root work_dir
    work_name="${1}"
    work_root="${TESTLAB_VM_ARTIFACTS}/work"
    mkdir -p "${work_root}" || return 1
    work_dir=$(mktemp -d "${work_root}/${work_name}.XXXXXX") || return 1
    # Record it in a file, because callers read the printed path in a subshell where a variable would be lost.
    # $$ is the command's own process, so two runs do not share a list.
    printf '%s\n' "${work_dir}" >>"${work_root}/.dirs.$$" || return 1
    printf '%s\n' "${work_dir}"
}

# @description: Removes every temporary folder that make_work_dir created in this run, and artifacts/work itself when it is then empty, so no work folder stays behind after an error or Ctrl-C.
# @exitcode: 0 always.
remove_work_dirs() {
    local work_dir work_root list_file
    work_root="${TESTLAB_VM_ARTIFACTS}/work"
    list_file="${work_root}/.dirs.$$"
    [ -f "${list_file}" ] || return 0
    # One folder per line, so a path with spaces stays whole.
    while IFS= read -r work_dir; do
        [ -n "${work_dir}" ] || continue
        rm -rf "${work_dir}"
    done <"${list_file}"
    rm -f "${list_file}"
    rmdir "${work_root}" 2>/dev/null || true
    return 0
}
