#!/usr/bin/env bash
# @file: cmd.image-check.sh
# @brief: Checks that the published images on quay.io exist and are recent.
# @description: Checks that the published images on quay.io exist and are recent.
# @source-dir: src/app/lib/cli
# @dest-dir: lib/cli
# @group: cli
# @category: command
# @json: no
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# A tag pushed more than this many days ago gets a warning.
MAX_AGE_DAYS=7

# @description: Reads the fedora-<version>-x86_64 and fedora-<version>-aarch64 tags of quay.io/vellamo/testlab-vm from quay.io's public tag API, without logging in, and warns when one is missing or older than MAX_AGE_DAYS.
# @arg: $@ - --help shows the image-check page; nothing else is accepted.
# @exitcode: 0 if both tags exist and are recent, 2 if quay.io could not be reached or curl is missing, 3 if a tag is missing or old, 4 on a usage error.
# @stdout: one line per recent tag.
# @stderr: a warning and a Fix line for each problem.
image_check() {
    local first_argument version arch tag_name response pushed_at age_days check_status
    first_argument="${1:-}"
    if [ "${first_argument}" = --help ]; then
        print_help_page image-check || print_error "help page not found: image-check" "reinstall testlab-vm"
        return 0
    fi
    if [ "$#" -gt 0 ]; then
        print_error "image-check takes no arguments: ${first_argument}" "run ./image-check --help"
        return "$(exit_code usage)"
    fi
    if find_missing_tool curl >/dev/null; then
        print_error_tool curl "install curl"
        return "$(exit_code environment)"
    fi
    version=$(newest_fedora_version) || {
        print_error "no kickstart file found in ${TESTLAB_VM_HOME}/kickstarts" "keep fedora-<version>.ks there"
        return "$(exit_code environment)"
    }
    check_status=0
    for arch in x86_64 aarch64; do
        tag_name="fedora-${version}-${arch}"
        # The public tag API needs no login; start_ts is when the tag was pushed, in seconds since 1970.
        response=$(curl --fail --silent --max-time 15 "https://quay.io/api/v1/repository/vellamo/testlab-vm/tag/?specificTag=${tag_name}&onlyActiveTags=true") || response=
        case "${response}" in
            *'"tags": []'*)
                print_error "warning: ${tag_name} is not on quay.io/vellamo/testlab-vm" "run ./image-build && ./image-push"
                check_status=$(exit_code failed)
                continue
                ;;
            *'"start_ts": '[0-9]*) ;;
            *)
                print_error "warning: quay.io could not be reached, so the check was skipped" "check the network, then run ./image-check again"
                return "$(exit_code environment)"
                ;;
        esac
        pushed_at=$(printf '%s\n' "${response}" | sed -n 's/.*"start_ts": \([0-9][0-9]*\).*/\1/p')
        age_days=$((($(date +%s) - pushed_at) / 86400))
        if [ "${age_days}" -gt "${MAX_AGE_DAYS}" ]; then
            print_error "warning: ${tag_name} was pushed ${age_days} days ago" "run ./image-build && ./image-push"
            check_status=$(exit_code failed)
        else
            echo "ok: ${tag_name} was pushed ${age_days} days ago"
        fi
    done
    return "${check_status}"
}

# Run the command when this file is executed directly, for example by ./image-check, and not when it is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    # shellcheck source=../core/fnc.run-command.sh
    source "$(dirname -- "${BASH_SOURCE[0]}")/../core/fnc.run-command.sh"
    run_command "${BASH_SOURCE[0]}" image_check "$@"
fi
