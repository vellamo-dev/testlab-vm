#!/usr/bin/env bash
# @file: fnc.newest-fedora-version.sh
# @brief: Prints the highest Fedora version that has a kickstart file.
# @description: Prints the highest Fedora version that has a kickstart file.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the highest version among the kickstart files kickstarts/fedora-<version>.ks.
# @exitcode: 0 if a kickstart file exists, 1 otherwise.
# @stdout: the version, for example 45.
newest_fedora_version() {
    local kickstart_file version
    version=
    # Keep the last match, which is the highest version.
    for kickstart_file in "${TESTLAB_VM_HOME}"/kickstarts/fedora-*.ks; do
        [ -f "${kickstart_file}" ] || continue
        version="${kickstart_file##*/fedora-}"
        version="${version%.ks}"
    done
    [ -n "${version}" ] || return 1
    printf '%s\n' "${version}"
}
