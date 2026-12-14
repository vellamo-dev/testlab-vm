#!/usr/bin/env bash
# @file: fnc.load-library.sh
# @brief: Sources every fnc and grp library file under core/ and fn/.
# @description: Sources every fnc and grp library file under core/ and fn/.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Sources fnc.*.sh and grp.*.sh from core/ and fn/ under the library home.
# @arg: $1 - path of the testlab-vm library home (TESTLAB_VM_HOME).
# @exitcode: 0 if every file was sourced, 1 if the home is missing.
load_library() {
    local library_home section_dir library_file
    library_home="${1}"
    [ -d "${library_home}" ] || return 1
    # Source core, then fn, so each helper can call functions already loaded.
    for section_dir in "${library_home}/core" "${library_home}/fn"; do
        # Source every fnc.* and grp.* file; skip the literal glob when a section has none.
        for library_file in "${section_dir}"/fnc.*.sh "${section_dir}"/grp.*.sh; do
            [ -f "${library_file}" ] || continue
            # shellcheck disable=SC1090 # path is built at runtime
            source "${library_file}"
        done
    done
    return 0
}
