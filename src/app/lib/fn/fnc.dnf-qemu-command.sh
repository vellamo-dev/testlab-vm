#!/usr/bin/env bash
# @file: fnc.dnf-qemu-command.sh
# @brief: Prints the Fedora command that installs QEMU and its UEFI firmware for a CPU type.
# @description: Prints the Fedora command that installs QEMU and its UEFI firmware for a CPU type.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the Fedora command that installs QEMU and its UEFI firmware for a CPU type.
# @arg: $1 - aarch64 or x86_64.
# @exitcode: 0
# @stdout: the dnf command.
dnf_qemu_command() {
    case "${1}" in
    aarch64) echo "sudo dnf install qemu-system-aarch64 qemu-img edk2-aarch64" ;;
    *) echo "sudo dnf install qemu-system-x86 qemu-img edk2-ovmf" ;;
    esac
}
