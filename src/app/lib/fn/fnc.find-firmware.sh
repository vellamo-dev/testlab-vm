#!/usr/bin/env bash
# @file: fnc.find-firmware.sh
# @brief: Prints the first UEFI firmware file found for a CPU type.
# @description: Prints the first UEFI firmware file found for a CPU type.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the first UEFI firmware file found for a CPU type.
# @arg: $1 - aarch64 or x86_64.
# @exitcode: 0 if a file was found, 1 otherwise.
# @stdout: the firmware path.
find_firmware() {
    local arch qemu_share candidate
    arch="${1}"
    qemu_share=$(dirname -- "$(command -v "qemu-system-${arch}")")/../share/qemu
    # Homebrew keeps the firmware beside QEMU; Fedora has it in edk2-ovmf (x86_64) and edk2-aarch64, and either can be installed on any CPU type.
    for candidate in "${qemu_share}/edk2-${arch}-code.fd" /usr/share/edk2/ovmf/OVMF_CODE.fd /usr/share/edk2/aarch64/QEMU_EFI.fd /usr/share/edk2/aarch64/QEMU_EFI-pflash.raw; do
        case "${arch}:${candidate}" in
        aarch64:/usr/share/edk2/ovmf/* | x86_64:/usr/share/edk2/aarch64/*) continue ;;
        esac
        if [ -f "${candidate}" ]; then
            printf '%s\n' "${candidate}"
            return 0
        fi
    done
    return 1
}
