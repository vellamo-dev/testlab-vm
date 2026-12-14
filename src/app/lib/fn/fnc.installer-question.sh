#!/usr/bin/env bash
# @file: fnc.installer-question.sh
# @brief: Tells whether the installer stopped at a question, and prints its reason.
# @description: Tells whether the installer stopped at a question, and prints its reason.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Checks the end of the installer log for an anaconda text prompt, either "Please make a selection from the above" or the yes/no question "Please respond 'yes' or 'no'", and prints the reason found above it, if any.
# @arg: $1 - the installer log file.
# @exitcode: 0 if a prompt is in the log tail, 1 otherwise.
# @stdout: the reason, for example the "Not enough space" message or the error of a yes/no question joined into one line, or nothing.
installer_question() {
    local log_file tail_text line reason before_prompt error_text
    log_file="${1}"
    [ -f "${log_file}" ] || return 1
    # Same reading as install_stage: only the end of the log, carriage returns split, escape codes dropped.
    tail_text=$(tail -c 65536 "${log_file}" 2>/dev/null | tr '\r' '\n' | sed $'s/\033\\[[0-9;?]*[a-zA-Z]//g; s/\033\\][^\007]*\007//g')
    case "${tail_text}" in
        *"Please respond 'yes' or 'no'"*)
            # The error sits between these two lines and can wrap, so join it into one line.
            case "${tail_text}" in
                *"The following error occurred during the installation:"*"Would you like to ignore"*)
                    error_text="${tail_text#*The following error occurred during the installation:}"
                    error_text="${error_text%%Would you like to ignore*}"
                    reason=$(printf '%s\n' "${error_text}" | tr '\n\t' '  ' | tr -s ' ' | sed 's/^ //; s/ $//')
                    ;;
            esac
            [ -z "${reason:-}" ] || printf '%s\n' "${reason}"
            return 0
            ;;
        *"Please make a selection from the above"*) ;;
        *) return 1 ;;
    esac
    # The reason is the nearest line above the prompt that says what is wrong; the prompt itself can wrap over lines.
    before_prompt="${tail_text%%Please make a selection from the above*}"
    reason=
    while IFS= read -r line; do
        case "${line}" in
            *"Not enough space"* | *"Error"* | *"error:"*) reason="${line}" ;;
        esac
    done <<EOF_BEFORE
${before_prompt}
EOF_BEFORE
    # Drop the tmux screen text that can sit before the message on the same line.
    reason="${reason##*F1 (B}"
    [ -z "${reason}" ] || printf '%s\n' "${reason}"
    return 0
}
