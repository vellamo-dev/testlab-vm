#!/usr/bin/env bash
# @file: fnc.install-stage.sh
# @brief: Finds the install stage from the end of the installer log.
# @description: Finds the install stage from the end of the installer log.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints the install stage found in the last part of the installer log, or the previous stage when the log shows nothing newer. Stages only move forward, numbered 1 starting, 2 downloading the installer image, 3 installer started, 4 checking storage, 5 downloading packages, 6 installing packages, 7 post-install steps.
# @arg: $1 - the installer log file.
# @arg: $2 - the previous stage, for example "1|Starting the installer".
# @exitcode: 0
# @stdout: the stage as "<number>|<text>".
install_stage() {
    local log_file previous_stage stage_text tail_text found_rank found_text line counts
    log_file="${1}"
    previous_stage="${2}"
    found_rank="${previous_stage%%|*}"
    found_text="${previous_stage#*|}"
    [ -f "${log_file}" ] || { printf '%s\n' "${previous_stage}"; return 0; }
    # Only the end of the log is read, because it grows. Carriage returns split the status lines, and escape codes are dropped.
    tail_text=$(tail -c 65536 "${log_file}" 2>/dev/null | tr '\r' '\n' | sed $'s/\033\\[[0-9;?]*[a-zA-Z]//g; s/\033\\][^\007]*\007//g')
    # Read the tail from oldest to newest, so the last marker found is the current stage.
    while IFS= read -r line; do
        stage_text=
        case "${line}" in
            *"Starting dracut-initqueue.service"* | *"Job dracut-initqueue.service/start running"*) stage_text="2|Downloading installer image (about 1 GB)" ;;
            *"Starting installer, one moment"* | *"for Fedora"*"started."* | *"Starting automated install"*) stage_text="3|Installer started" ;;
            *"Checking storage configuration"*) stage_text="4|Checking storage configuration" ;;
            *"Downloading packages"*) stage_text="5|Downloading packages" ;;
            *"Installing "*"("*/*")"*)
                counts="${line##*\(}"
                counts="${counts%%\)*}"
                stage_text="6|Installing packages ${counts}"
                ;;
            *"Performing post-installation setup tasks"* | *"Configuring installed system"* | *"Running post-installation scripts"*) stage_text="7|Running post-install steps" ;;
        esac
        [ -n "${stage_text}" ] || continue
        # Package counts change within the same stage, so an equal rank is kept only for that stage.
        if [ "${stage_text%%|*}" -gt "${found_rank}" ] || { [ "${stage_text%%|*}" -eq "${found_rank}" ] && [ "${stage_text%%|*}" -eq 6 ]; }; then
            found_rank="${stage_text%%|*}"
            found_text="${stage_text#*|}"
        fi
    done <<EOF_TAIL
${tail_text}
EOF_TAIL
    printf '%s|%s\n' "${found_rank}" "${found_text}"
}
