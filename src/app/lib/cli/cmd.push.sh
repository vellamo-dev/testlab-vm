#!/usr/bin/env bash
# @file: cmd.push.sh
# @brief: Logs in to quay.io with the private settings in .env and pushes the built base VM image there as an OCI artifact.
# @description: Logs in to quay.io with the private settings in .env and pushes the built base VM image there as an OCI artifact.
# @source-dir: src/app/lib/cli
# @dest-dir: lib/cli
# @group: cli
# @category: command
# @json: no
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Makes sure podman can be reached. On macOS podman runs in a Linux virtual machine: the machine's own state is checked, and when it is not running it is started and left running.
# @exitcode: 0 if podman was already running, 10 if this call started the podman machine and it is ready, 1 if podman cannot be reached.
# @stdout: "Starting the podman machine..." and, once it is ready, "ready in N s" on the same line.
# @stderr: that podman is not running, or that the running machine cannot be reached, podman's own error, and a Fix line.
push_ensure_podman_running() {
    local podman_error machine_names machine_name machine_state started_at start_status=0
    if [ "$(uname -s)" = Darwin ]; then
        machine_names=$(podman machine list --quiet 2>/dev/null)
        if [ -z "${machine_names}" ]; then
            print_error "podman is not running" "run podman machine init, then podman machine start"
            return 1
        fi
        # Use podman-machine-default, or the only machine if that one does not exist.
        machine_name=podman-machine-default
        if ! printf '%s\n' "${machine_names}" | grep -qx podman-machine-default && [ "$(printf '%s\n' "${machine_names}" | wc -l)" -eq 1 ]; then
            machine_name="${machine_names}"
        fi
        machine_state=$(podman machine inspect --format '{{.State}}' "${machine_name}" 2>/dev/null)
        if [ "${machine_state}" = running ]; then
            podman_error=$(podman info 2>&1 >/dev/null) && return 0
            [ -z "${podman_error}" ] || printf '%s\n' "${podman_error}" >&2
            print_error "podman machine ${machine_name} is running but podman cannot reach it" "run podman machine stop ${machine_name}, then podman machine start ${machine_name}"
            return 1
        fi
        printf 'Starting the podman machine...'
        started_at=$SECONDS
        # --update-connection=false keeps the default connection as it is and never asks.
        podman_error=$(podman machine start --update-connection=false "${machine_name}" 2>&1 >/dev/null) || start_status=$?
        if [ "${start_status}" -eq 0 ] && podman info >/dev/null 2>&1; then
            printf ' ready in %d s\n' "$((SECONDS - started_at))"
            return 10
        fi
        printf '\n'
        # After a failed start, podman's start error is more useful than the connection error.
        [ -n "${podman_error}" ] || podman_error=$(podman info 2>&1 >/dev/null)
        [ -z "${podman_error}" ] || printf '%s\n' "${podman_error}" >&2
        print_error "podman is not running" "run podman machine start ${machine_name}"
        return 1
    fi
    podman info >/dev/null 2>&1 && return 0
    podman_error=$(podman info 2>&1 >/dev/null)
    [ -z "${podman_error}" ] || printf '%s\n' "${podman_error}" >&2
    print_error "podman is not running" "read the podman error above"
    return 1
}

# @description: Starts a step line, such as "Logging in to quay.io...". On a terminal the line stays open so the result can follow it; otherwise it is printed when the step ends.
# @arg: $1 - the step text, ending in "...".
# @exitcode: 0
# @stdout: the step text, on a terminal.
push_step_begin() {
    [ ! -t 1 ] || printf '%s' "${1}"
}

# @description: Ends the step line started by push_step_begin with its result, for example " done".
# @arg: $1 - the step text given to push_step_begin.
# @arg: $2 - the result text, starting with a space.
# @exitcode: 0
# @stdout: the finished step line.
push_step_end() {
    if [ -t 1 ]; then
        printf '%s\n' "${2}"
    else
        printf '%s%s\n' "${1}" "${2}"
    fi
}

# @description: Uploads the local artifact to the registry with podman artifact push, showing the elapsed time while it runs. podman artifact push shows no progress of its own on macOS, where podman is a remote client. podman's output is kept and printed afterwards, so its errors stay visible.
# @arg: $1 - the login authfile.
# @arg: $2 - the artifact reference, repository:tag.
# @arg: $3 - the line to show while uploading, for example "Uploading 2.4 GB to quay.io/...".
# @exitcode: the status of podman artifact push.
# @stdout: the upload line, rewritten in place with the elapsed time on a terminal, or printed once otherwise; then podman's own output.
push_upload() {
    local auth_file reference upload_text output_file push_pid push_status=0 started_at terminal=0
    auth_file="${1}"
    reference="${2}"
    upload_text="${3}"
    output_file="$(dirname -- "${auth_file}")/push-output.txt"
    [ ! -t 1 ] || terminal=1
    started_at=$SECONDS
    podman artifact push --authfile "${auth_file}" "${reference}" >"${output_file}" 2>&1 &
    push_pid=$!
    # Ctrl-C or a stop request ends this push's own upload.
    trap 'kill "${push_pid}" 2>/dev/null || true; [ "${terminal}" = 0 ] || printf "\n"; exit 130' INT
    trap 'kill "${push_pid}" 2>/dev/null || true; [ "${terminal}" = 0 ] || printf "\n"; exit 143' TERM
    if [ "${terminal}" = 1 ]; then
        while [ -n "$(jobs -rp)" ]; do
            printf '\r\033[K%s   %s' "${upload_text}" "$(format_elapsed "$((SECONDS - started_at))")"
            sleep 2
        done
        printf '\r\033[K%s   %s\n' "${upload_text}" "$(format_elapsed "$((SECONDS - started_at))")"
    else
        printf '%s\n' "${upload_text}"
        while [ -n "$(jobs -rp)" ]; do
            sleep 2
        done
    fi
    wait "${push_pid}" || push_status=$?
    trap 'exit 130' INT
    trap 'exit 143' TERM
    [ ! -s "${output_file}" ] || cat "${output_file}"
    return "${push_status}"
}

# @description: Pushes fedora-<version>-<arch>.qcow2 from the current folder to quay.io/vellamo/testlab-vm under the tag fedora-<version>-<arch>, which each push overwrites, after logging in with QUAY_USERNAME and QUAY_TOKEN from the private settings file.
# @arg: $@ - --help shows the push page; nothing else is accepted.
# @exitcode: 0 if the tag was pushed, 2 if this machine cannot push (including podman not running, or a missing .env or variable), 3 if the login or podman failed, 4 on a usage error.
# @stdout: one line per step, the upload time, the pushed tag with the time it took and its digest, and a note when the podman machine was started.
# @stderr: an error and a Fix line.
push() {
    local arch version image_file tag_name repository env_file login_dir first_argument push_status
    local image_size digest add_output push_started_at ensure_status machine_started step_text
    first_argument="${1:-}"
    if [ "${first_argument}" = --help ]; then
        print_help_page push || print_error "help page not found: push" "reinstall testlab-vm"
        return 0
    fi
    if [ "$#" -gt 0 ]; then
        print_error "image-push takes no arguments: ${first_argument}" "run ./image-push --help"
        return "$(exit_code usage)"
    fi
    push_started_at=$SECONDS
    repository=quay.io/vellamo/testlab-vm
    arch=$(machine_arch) || { print_error "unsupported CPU: $(uname -m)" "use an arm64 or x86_64 machine"; return "$(exit_code environment)"; }
    version=$(newest_fedora_version) || { print_error "no kickstart file found in ${TESTLAB_VM_HOME}/kickstarts" "keep fedora-<version>.ks there"; return "$(exit_code environment)"; }
    image_file="${TESTLAB_VM_ARTIFACTS}/images/fedora-${version}-${arch}.qcow2"
    if find_missing_tool podman >/dev/null; then
        print_error_tool podman "install podman 5.7 or newer"
        return "$(exit_code environment)"
    fi
    # push replaces the tag with podman artifact add --replace, which needs podman 5.7 or newer.
    podman_can_replace || { print_error "this podman cannot replace an artifact tag (needs podman 5.7 or newer)" "install podman 5.7 or newer"; return "$(exit_code environment)"; }
    # Check the image and the settings before podman is started, so a missing file costs no machine start.
    [ -f "${image_file}" ] || { print_error "artifacts/images/fedora-${version}-${arch}.qcow2 not found" "run ./image-build first"; return "$(exit_code environment)"; }
    env_file=$(private_env_file)
    check_private_settings "${env_file}" || return "$(exit_code environment)"
    check_env_mode "${env_file}"
    machine_started=no
    ensure_status=0
    push_ensure_podman_running || ensure_status=$?
    case "${ensure_status}" in
        0) ;;
        10) machine_started=yes ;;
        *) return "$(exit_code environment)" ;;
    esac
    step_text="Logging in to quay.io..."
    push_step_begin "${step_text}"
    login_dir=$(make_work_dir login) || { print_error "cannot create a temporary folder in artifacts/work" "check that artifacts/work can be written"; [ "${machine_started}" != yes ] || echo "The podman machine was started for this push and is still running."; return "$(exit_code failed)"; }
    # The token goes to podman through stdin, never on the command line.
    # podman's own error goes to stderr; the token stays on stdin and is never printed.
    if ! read_private_value "${env_file}" QUAY_TOKEN | podman login quay.io --username "$(read_private_value "${env_file}" QUAY_USERNAME)" --password-stdin --authfile "${login_dir}/auth.json" >/dev/null; then
        push_step_end "${step_text}" " failed"
        rm -rf "${login_dir}"
        print_error "podman login to quay.io failed" "check QUAY_USERNAME and QUAY_TOKEN in ${env_file} and the network"
        [ "${machine_started}" != yes ] || echo "The podman machine was started for this push and is still running."
        return "$(exit_code failed)"
    fi
    push_step_end "${step_text}" " done"
    # Push under the one tag; a new push replaces what the tag pointed at.
    image_size=$(format_size "$(wc -c <"${image_file}" | tr -d ' ')")
    step_text="Preparing ${image_file##*/} (${image_size})..."
    push_step_begin "${step_text}"
    tag_name="fedora-${version}-${arch}"
    # podman artifact add prints the digest of the stored artifact; keep it for the summary instead of showing it bare.
    add_output=$(podman artifact add --replace "${repository}:${tag_name}" "${image_file}") || {
        push_step_end "${step_text}" " failed"
        [ -z "${add_output}" ] || printf '%s\n' "${add_output}" >&2
        rm -rf "${login_dir}"
        print_error "podman could not prepare ${image_file##*/} for upload" "read the podman error above"
        [ "${machine_started}" != yes ] || echo "The podman machine was started for this push and is still running."
        return "$(exit_code failed)"
    }
    push_step_end "${step_text}" " done"
    digest=$(printf '%s\n' "${add_output}" | tail -n 1 | tr -d '[:space:]')
    case "${digest}" in
        sha256:*) ;;
        ?*) digest="sha256:${digest}" ;;
    esac
    push_status=0
    push_upload "${login_dir}/auth.json" "${repository}:${tag_name}" "Uploading ${image_size} to ${repository}:${tag_name}..." || push_status=$(exit_code failed)
    # podman keeps its own local copy of the artifact after add; remove it whether the upload worked or not.
    podman artifact rm "${repository}:${tag_name}" >/dev/null 2>&1 || true
    rm -rf "${login_dir}"
    if [ "${push_status}" -eq 0 ]; then
        echo "Pushed ${repository}:${tag_name} in $(format_elapsed "$((SECONDS - push_started_at))")"
        [ -z "${digest}" ] || echo "Digest: ${digest}"
    else
        print_error "podman could not push ${repository}:${tag_name}" "check the network and the quay.io permissions of QUAY_USERNAME"
    fi
    [ "${machine_started}" != yes ] || echo "The podman machine was started for this push and is still running."
    return "${push_status}"
}

# Run the command when this file is executed directly, for example by ./image-push, and not when it is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    # shellcheck source=../core/fnc.run-command.sh
    source "$(dirname -- "${BASH_SOURCE[0]}")/../core/fnc.run-command.sh"
    run_command "${BASH_SOURCE[0]}" push "$@"
fi
