#!/usr/bin/env bash
# @file: fnc.run-installer.sh
# @brief: Runs the unattended Fedora installer in QEMU.
# @description: Runs the unattended Fedora installer in QEMU.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Boots the installer kernel in QEMU with UEFI firmware and waits until the kickstart powers the VM off. The installer output goes to a log file. QEMU is stopped if it runs longer than 90 minutes, because the installer itself waits forever, for example on a stalled download.
# @arg: $1 - aarch64 or x86_64.
# @arg: $2 - the QEMU accelerator: hvf or kvm.
# @arg: $3 - the UEFI firmware file.
# @arg: $4 - the qcow2 disk to install onto.
# @arg: $5 - the installer vmlinuz.
# @arg: $6 - the installer initrd with the kickstart file appended.
# @arg: $7 - the Fedora Everything os URL, used as inst.repo.
# @arg: $8 - the kickstart file name inside the initrd.
# @arg: $9 - the log file for the installer output.
# @exitcode: 0 if QEMU ended normally and the installer did not stop on a fatal error, 1 if the installer stopped and this function printed why (a fatal error, a question or the time limit), 2 if QEMU itself failed and nothing was printed.
# @stdout: the progress line, rewritten in place on a terminal or one line per new stage otherwise, then the time it took.
# @stderr: why the installer stopped, when it did.
run_installer() {
    local arch accel firmware disk kernel initrd repo_url ks_name log_file machine_type
    local qemu_pid qemu_running qemu_status elapsed time_limit started_at question_reason
    local progress_terminal progress_stage progress_shown progress_line_open
    arch="${1}"
    accel="${2}"
    firmware="${3}"
    disk="${4}"
    kernel="${5}"
    initrd="${6}"
    repo_url="${7}"
    ks_name="${8}"
    log_file="${9}"
    machine_type=virt
    [ "${arch}" != x86_64 ] || machine_type=q35
    time_limit=5400
    started_at=$SECONDS
    # A terminal gets one line rewritten in place; anything else gets one line per stage.
    progress_terminal=0
    [ ! -t 1 ] || progress_terminal=1
    progress_stage="1|Starting the installer"
    progress_shown=
    progress_line_open=0
    # An earlier run can leave its log behind, and QEMU empties the file only once it opens it, which can be after the first check. Empty it now, so the progress, question and fatal-error checks see only this run.
    : >"${log_file}"
    # Two console= entries cover both CPU types; the kernel ignores the one that does not exist.
    # inst.nosave keeps the input kickstart and the installer logs in /var/log/anaconda out of the image; install.log still comes from the serial console.
    "qemu-system-${arch}" -machine "${machine_type},accel=${accel}" -cpu host -m 4096 -smp 4 -no-reboot \
        -display none -monitor none -serial "file:${log_file}" -bios "${firmware}" \
        -drive "file=${disk},if=virtio,format=qcow2" -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
        -kernel "${kernel}" -initrd "${initrd}" \
        -append "inst.ks=file:/${ks_name} inst.repo=${repo_url} inst.text inst.nosave=input_ks,logs console=ttyS0,115200n8 console=ttyAMA0,115200n8" &
    qemu_pid=$!
    # Ctrl-C or a stop request ends this build's own QEMU, so no installer keeps running in the background. An open progress line is finished first.
    trap '[ "${progress_line_open}" != 1 ] || printf "\n"; kill "${qemu_pid}" 2>/dev/null || true; exit 130' INT
    trap '[ "${progress_line_open}" != 1 ] || printf "\n"; kill "${qemu_pid}" 2>/dev/null || true; exit 143' TERM
    # Poll the job list, because kill -0 still succeeds on a QEMU that has ended but is not yet collected. The last pass, after QEMU has ended, only shows the final progress.
    elapsed=0
    while :; do
        qemu_running=$(jobs -rp)
        if [ -n "${qemu_running}" ] && [ "${elapsed}" -ge "${time_limit}" ]; then
            kill "${qemu_pid}" 2>/dev/null || true
            wait "${qemu_pid}" 2>/dev/null || true
            trap 'exit 130' INT
            trap 'exit 143' TERM
            [ "${progress_line_open}" != 1 ] || printf '\n'
            print_error "the installer did not finish in $((time_limit / 60)) minutes and was stopped" "read artifacts/cache/$(basename -- "$(dirname -- "${log_file}")")/${log_file##*/}, then run ./image-build again"
            return 1
        fi
        progress_stage=$(install_stage "${log_file}" "${progress_stage}")
        if [ "${progress_terminal}" = 1 ]; then
            printf '\r\033[K%s' "$(progress_line "${progress_stage}" "${disk}" "$((SECONDS - started_at))")"
            progress_line_open=1
        elif [ "${progress_stage#*|}" != "${progress_shown}" ]; then
            printf '%s\n' "$(progress_line "${progress_stage}" "${disk}" "$((SECONDS - started_at))")"
            progress_shown="${progress_stage#*|}"
        fi
        [ -n "${qemu_running}" ] || break
        if question_reason=$(installer_question "${log_file}"); then
            kill "${qemu_pid}" 2>/dev/null || true
            wait "${qemu_pid}" 2>/dev/null || true
            trap 'exit 130' INT
            trap 'exit 143' TERM
            [ "${progress_line_open}" != 1 ] || printf '\n'
            if [ -n "${question_reason}" ]; then
                print_error "the installer stopped and asked a question: ${question_reason}" "read artifacts/cache/$(basename -- "$(dirname -- "${log_file}")")/${log_file##*/}"
            else
                print_error "the installer stopped and asked a question" "read artifacts/cache/$(basename -- "$(dirname -- "${log_file}")")/${log_file##*/}"
            fi
            return 1
        fi
        sleep 2
        elapsed=$((elapsed + 2))
    done
    # QEMU has ended; the command-wide traps handle a later stop.
    trap 'exit 130' INT
    trap 'exit 143' TERM
    [ "${progress_line_open}" != 1 ] || printf '\n'
    qemu_status=0
    wait "${qemu_pid}" || qemu_status=$?
    [ "${qemu_status}" -eq 0 ] || return 2
    # With -no-reboot a failed installer also ends QEMU normally, so look for the installer's own fatal message.
    if grep -aq "dracut: FATAL" "${log_file}"; then
        print_error "the installer stopped on a fatal error: $(grep -a 'dracut: FATAL' "${log_file}" | head -n 1 | sed 's/^.*dracut: //')" "run ./image-build again, the installer download is flaky; details are in artifacts/cache/$(basename -- "$(dirname -- "${log_file}")")/${log_file##*/}"
        return 1
    fi
    echo "Done in $(format_elapsed "$((SECONDS - started_at))")"
}
