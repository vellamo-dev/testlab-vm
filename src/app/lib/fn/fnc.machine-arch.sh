#!/usr/bin/env bash
# @file: fnc.machine-arch.sh
# @brief: Prints this machine's CPU type in Fedora's naming.
# @description: Prints this machine's CPU type in Fedora's naming.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the CPU type of this machine as Fedora names it.
# @exitcode: 0 if the CPU is supported, 1 otherwise.
# @stdout: aarch64 or x86_64.
machine_arch() {
    case "$(uname -m)" in
        arm64 | aarch64) printf '%s\n' aarch64 ;;
        x86_64) printf '%s\n' x86_64 ;;
        *) return 1 ;;
    esac
    return 0
}
