#!/usr/bin/env bash
# @file: fnc.check-kvm.sh
# @brief: Checks that QEMU can use KVM.
# @description: Checks that QEMU can use KVM.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Checks that QEMU can use KVM: the device exists and this user can read and write it. image-build has no slow fallback without KVM.
# @arg: $1 - the KVM device, /dev/kvm.
# @exitcode: 0 if KVM can be used, 2 otherwise.
# @stderr: what is wrong and a Fix line.
check_kvm() {
    local kvm_device
    kvm_device="${1}"
    if [ ! -e "${kvm_device}" ]; then
        print_error "${kvm_device} not found, so QEMU cannot use KVM" "enable virtualisation (VT-x/AMD-V) in the firmware settings, or nested virtualisation if this is a VM, then check with ls -l ${kvm_device}"
        return "$(exit_code environment)"
    fi
    if [ ! -r "${kvm_device}" ] || [ ! -w "${kvm_device}" ]; then
        print_error "no permission to use ${kvm_device}" "run sudo usermod -aG kvm $(id -un), then log out and in"
        return "$(exit_code environment)"
    fi
}
