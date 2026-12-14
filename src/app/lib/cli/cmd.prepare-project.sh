#!/usr/bin/env bash
# @file: cmd.prepare-project.sh
# @brief: Prepares a fresh copy of the project: makes the root commands executable, limits .env to its owner and checks this machine.
# @description: Prepares a fresh copy of the project: makes the root commands executable, limits .env to its owner and checks this machine.
# @source-dir: src/app/lib/cli
# @dest-dir: lib/cli
# @group: cli
# @category: command
# @json: no
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Makes image-build, image-push, image-check and clean-artifacts executable and sets an existing .env to mode 600, then checks what building needs (errors) and what pushing needs (warnings). Installs nothing and never uses sudo or starts the podman machine.
# @arg: $@ - --help shows the prepare-project page; nothing else is accepted.
# @exitcode: 0 if this machine can build, 2 if a build check failed or the commands could not be made executable, 4 on a usage error.
# @stdout: one line per check and a summary line.
# @stderr: each missing item or warning with a Fix line.
prepare_project() {
    local first_argument project_dir command_name already_executable arch os_name qemu_fix tool_fix package_install tool_name firmware env_file mode_warning build_missing push_missing
    first_argument="${1:-}"
    if [ "${first_argument}" = --help ]; then
        print_help_page prepare-project || print_error "help page not found: prepare-project" "reinstall testlab-vm"
        return 0
    fi
    if [ "$#" -gt 0 ]; then
        print_error "prepare-project takes no arguments: ${first_argument}" "run bash src/app/lib/cli/cmd.prepare-project.sh --help"
        return "$(exit_code usage)"
    fi
    project_dir="${TESTLAB_VM_ARTIFACTS%/*}"
    # The only change: a copied project can lose the executable bits of the root commands.
    already_executable=yes
    for command_name in image-build image-push image-check clean-artifacts; do
        [ -x "${project_dir}/${command_name}" ] || already_executable=no
    done
    if ! chmod 755 "${project_dir}/image-build" "${project_dir}/image-push" "${project_dir}/image-check" "${project_dir}/clean-artifacts"; then
        print_error "cannot make the commands executable" "run chmod 755 image-build image-push image-check clean-artifacts in ${project_dir}"
        return "$(exit_code environment)"
    fi
    if [ "${already_executable}" = yes ]; then
        echo "ok: image-build, image-push, image-check and clean-artifacts were already executable"
    else
        echo "Made image-build, image-push, image-check and clean-artifacts executable"
    fi
    arch=$(machine_arch) || {
        print_error "unsupported CPU: $(uname -m)" "use an arm64 or x86_64 machine"
        return "$(exit_code environment)"
    }
    os_name=$(uname -s)
    # Install commands for this OS: Homebrew on macOS, Fedora packages for this CPU type on Linux.
    package_install="brew install"
    qemu_fix="brew install qemu"
    if [ "${os_name}" != Darwin ]; then
        qemu_fix=$(dnf_qemu_command "${arch}")
        package_install="sudo dnf install"
    fi
    echo "Checks for image-build:"
    build_missing=
    for tool_name in "qemu-system-${arch}" qemu-img curl cpio gzip; do
        if ! find_missing_tool "${tool_name}" >/dev/null; then
            echo "ok: ${tool_name}"
            continue
        fi
        case "${tool_name}" in
        qemu-*) tool_fix="install qemu with ${qemu_fix}" ;;
        *) tool_fix="install it with ${package_install} ${tool_name}" ;;
        esac
        print_error_tool "${tool_name}" "${tool_fix}"
        build_missing="${build_missing}, ${tool_name}"
    done
    if firmware=$(find_firmware "${arch}"); then
        echo "ok: UEFI firmware ${firmware}"
    else
        print_error "no UEFI firmware found for ${arch}" "install it with ${qemu_fix}"
        build_missing="${build_missing}, UEFI firmware"
    fi
    if [ "${os_name}" != Darwin ]; then
        if check_kvm /dev/kvm; then
            echo "ok: /dev/kvm"
        else
            build_missing="${build_missing}, /dev/kvm"
        fi
    fi
    echo "Checks for image-push (warnings only):"
    push_missing=
    if find_missing_tool podman >/dev/null; then
        print_error "warning: podman not found" "install podman 5.7 or newer with ${package_install} podman"
        push_missing="${push_missing}, podman"
    elif ! podman_can_replace; then
        print_error "warning: this podman cannot replace an artifact tag (needs podman 5.7 or newer)" "install podman 5.7 or newer with ${package_install} podman"
        push_missing="${push_missing}, podman 5.7 or newer"
    else
        echo "ok: podman 5.7 or newer"
        # Only list the machines; image-push starts a stopped machine itself.
        if [ "${os_name}" = Darwin ]; then
            if [ -n "$(podman machine list --quiet 2>/dev/null)" ]; then
                echo "ok: podman machine"
            else
                print_error "warning: no podman machine" "run podman machine init"
                push_missing="${push_missing}, podman machine"
            fi
        fi
    fi
    env_file=$(private_env_file)
    if check_private_settings "${env_file}"; then
        echo "ok: ${env_file} has QUAY_USERNAME and QUAY_TOKEN"
    else
        push_missing="${push_missing}, .env"
    fi
    # Like the executable bits, limit .env to its owner when other users can open it; only its mode is read, never its content.
    if [ -f "${env_file}" ]; then
        mode_warning=$(check_env_mode "${env_file}" 2>&1)
        if [ -z "${mode_warning}" ]; then
            echo "ok: ${env_file} is readable only by you"
        elif chmod 600 "${env_file}"; then
            echo "ok: ${env_file} set to mode 600"
        else
            printf '%s\n' "${mode_warning}" >&2
            push_missing="${push_missing}, .env mode 600"
        fi
    fi
    if [ -n "${build_missing}" ]; then
        echo "Not ready to build. Missing: ${build_missing#, }${push_missing:+. For pushing also: ${push_missing#, }}"
        return "$(exit_code environment)"
    fi
    if [ -n "${push_missing}" ]; then
        echo "Ready to build. For pushing, fix: ${push_missing#, }"
    else
        echo "Ready to build and to push."
    fi
}

# Run the command when this file is executed directly, for example by bash src/app/lib/cli/cmd.prepare-project.sh, and not when it is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    # shellcheck source=../core/fnc.run-command.sh
    source "$(dirname -- "${BASH_SOURCE[0]}")/../core/fnc.run-command.sh"
    run_command "${BASH_SOURCE[0]}" prepare_project "$@"
fi
