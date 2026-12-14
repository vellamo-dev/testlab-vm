#!/usr/bin/env bash
# @file: cmd.build.sh
# @brief: Builds a blank Fedora base VM image for this CPU with QEMU.
# @description: Builds a blank Fedora base VM image for this CPU with QEMU.
# @source-dir: src/app/lib/cli
# @dest-dir: lib/cli
# @group: cli
# @category: command
# @json: no
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Checks that the tools the build needs are installed.
# @arg: $1 - aarch64 or x86_64.
# @exitcode: 0 if all are present, 2 if one is missing.
# @stderr: the missing tool and a Fix line.
build_check_tools() {
    local arch missing_tool fix
    arch="${1}"
    missing_tool=$(find_missing_tool "qemu-system-${arch}" qemu-img cpio gzip curl) || return 0
    fix="install ${missing_tool}"
    case "$(uname -s):${missing_tool}" in
    Darwin:qemu-*) fix="install qemu (brew install qemu on macOS, or dnf install qemu-system-x86 qemu-img edk2-ovmf on Fedora)" ;;
    *:qemu-*) fix="install qemu with $(dnf_qemu_command "${arch}")" ;;
    esac
    print_error_tool "${missing_tool}" "${fix}"
    return "$(exit_code environment)"
}

# @description: Downloads the installer kernel and initrd into the cache folder, once.
# @arg: $1 - the Fedora Everything os URL.
# @arg: $2 - the cache folder.
# @exitcode: 0 if both files are in the cache, 3 if a download failed.
# @stderr: the failed download and a Fix line.
build_download_installer() {
    local repo_url cache_dir file_name
    repo_url="${1}"
    cache_dir="${2}"
    # Fetch each installer file the QEMU boot needs.
    for file_name in vmlinuz initrd.img; do
        if ! download_once "${repo_url}/images/pxeboot/${file_name}" "${cache_dir}/${file_name}"; then
            print_error "download failed: ${repo_url}/images/pxeboot/${file_name}" "check the network and that this Fedora version has been released"
            return "$(exit_code failed)"
        fi
    done
}

# @description: Installs Fedora from the newest kickstart file onto a new qcow2 image in the current folder.
# @arg: $@ - --help shows the build page; nothing else is accepted.
# @exitcode: 0 if the image was built, 2 if this machine cannot build (including no usable KVM on Linux), 3 if the install failed, 4 on a usage error.
# @stdout: progress lines and the image name.
# @stderr: an error and a Fix line.
build() {
    local arch accel firmware version repo_url cache_dir disk_file initrd_file install_status first_argument disk_bytes image_file write_status
    first_argument="${1:-}"
    if [ "${first_argument}" = --help ]; then
        print_help_page build || print_error "help page not found: build" "reinstall testlab-vm"
        return 0
    fi
    if [ "$#" -gt 0 ]; then
        print_error "image-build takes no arguments: ${first_argument}" "run ./image-build --help"
        return "$(exit_code usage)"
    fi
    arch=$(machine_arch) || {
        print_error "unsupported CPU: $(uname -m)" "use an arm64 or x86_64 machine"
        return "$(exit_code environment)"
    }
    build_check_tools "${arch}" || return $?
    firmware=$(find_firmware "${arch}") || {
        if [ "$(uname -s)" = Darwin ]; then
            print_error "no UEFI firmware found for ${arch}" "install qemu with brew install qemu, or edk2-ovmf with dnf"
        else
            print_error "no UEFI firmware found for ${arch}" "install it with $(dnf_qemu_command "${arch}")"
        fi
        return "$(exit_code environment)"
    }
    version=$(newest_fedora_version) || {
        print_error "no kickstart file found in ${TESTLAB_VM_HOME}/kickstarts" "keep fedora-<version>.ks there"
        return "$(exit_code environment)"
    }
    # macOS uses Apple's hypervisor, Linux uses KVM.
    accel=kvm
    [ "$(uname -s)" != Darwin ] || accel=hvf
    [ "${accel}" != kvm ] || check_kvm /dev/kvm || return $?
    repo_url="https://dl.fedoraproject.org/pub/fedora/linux/releases/${version}/Everything/${arch}/os"
    cache_dir="${TESTLAB_VM_ARTIFACTS}/cache/${version}-${arch}"
    mkdir -p "${cache_dir}" || {
        print_error "cannot create the folder artifacts/cache/${version}-${arch}" "check that you own ${TESTLAB_VM_ARTIFACTS} and that its disk has free space (ls -ld ${TESTLAB_VM_ARTIFACTS}; df -h ${TESTLAB_VM_ARTIFACTS%/*}), then run ./image-build again"
        return "$(exit_code environment)"
    }
    echo "Downloading the Fedora ${version} installer (${arch})."
    build_download_installer "${repo_url}" "${cache_dir}" || return $?
    disk_file="${cache_dir}/install-disk.qcow2"
    initrd_file="${cache_dir}/initrd-ks.img"
    image_file="${TESTLAB_VM_ARTIFACTS}/images/fedora-${version}-${arch}.qcow2"
    inject_kickstart "${TESTLAB_VM_HOME}/kickstarts/fedora-${version}.ks" "${cache_dir}/initrd.img" "${initrd_file}" \
        || {
        print_error "cannot add the kickstart file to the initrd" "check that cpio and gzip work"
        return "$(exit_code failed)"
    }
    qemu-img create -q -f qcow2 "${disk_file}" 5G || {
        rm -f "${disk_file}" "${initrd_file}"
        print_error "qemu-img create could not make artifacts/cache/${version}-${arch}/install-disk.qcow2" "read the qemu-img error above, check free space with df -h ${cache_dir}, then run ./image-build again"
        return "$(exit_code failed)"
    }
    echo "Installing with ${accel}. The installer first downloads about 1 GB, so allow 10 to 30 minutes. Log: artifacts/cache/${version}-${arch}/install.log"
    install_status=0
    run_installer "${arch}" "${accel}" "${firmware}" "${disk_file}" "${cache_dir}/vmlinuz" "${initrd_file}" "${repo_url}" "fedora-${version}.ks" "${cache_dir}/install.log" || install_status=$?
    # A failed installer powers off too and leaves an almost empty disk, so a small disk is not an image.
    if [ "${install_status}" -eq 0 ]; then
        disk_bytes=$(wc -c <"${disk_file}")
        [ "$((disk_bytes))" -gt 536870912 ] || install_status=2
    fi
    if [ "${install_status}" -ne 0 ]; then
        rm -f "${disk_file}" "${initrd_file}"
        # run_installer returns 1 after it printed why it stopped; report the other failures, such as a QEMU error (2) or a disk left almost empty (2).
        [ "${install_status}" -eq 1 ] || print_error "the install failed" "read artifacts/cache/${version}-${arch}/install.log"
        return "$(exit_code failed)"
    fi
    mkdir -p "${image_file%/*}" || {
        rm -f "${disk_file}" "${initrd_file}"
        print_error "cannot create the folder artifacts/images" "check that you own ${TESTLAB_VM_ARTIFACTS} and that its disk has free space (ls -ld ${TESTLAB_VM_ARTIFACTS}; df -h ${TESTLAB_VM_ARTIFACTS%/*}), then run ./image-build again"
        return "$(exit_code environment)"
    }
    # Write the image under a .part name and rename it only when complete, so a failed or stopped build never replaces a good image.
    trap 'rm -f "${image_file}.part"; exit 130' INT
    trap 'rm -f "${image_file}.part"; exit 143' TERM
    write_status=0
    qemu-img convert -c -O qcow2 "${disk_file}" "${image_file}.part" || write_status=$?
    [ "${write_status}" -ne 0 ] || mv -f "${image_file}.part" "${image_file}" || write_status=$?
    trap 'exit 130' INT
    trap 'exit 143' TERM
    rm -f "${image_file}.part" "${disk_file}" "${initrd_file}"
    if [ "${write_status}" -ne 0 ]; then
        print_error "cannot write artifacts/images/fedora-${version}-${arch}.qcow2" "read the error above, check free space with df -h ${image_file%/*}, then run ./image-build again"
        return "$(exit_code failed)"
    fi
    echo "Built: artifacts/images/fedora-${version}-${arch}.qcow2"
}

# Run the command when this file is executed directly, for example by ./image-build, and not when it is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    # shellcheck source=../core/fnc.run-command.sh
    source "$(dirname -- "${BASH_SOURCE[0]}")/../core/fnc.run-command.sh"
    run_command "${BASH_SOURCE[0]}" build "$@"
fi
