#!/usr/bin/env bash
# @file: fnc.print-help-page.sh
# @brief: Prints one Markdown help page.
# @description: Prints one Markdown help page.
# @source-dir: src/app/lib/core
# @dest-dir: lib/core
# @group: core
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Prints a help page from share/help, found from the library home.
# @arg: $1 - the page id: build, push or clean.
# @exitcode: 0 if the page was printed, 3 if the help folder is missing, 4 if the page is unknown.
# @stdout: the page.
print_help_page() {
    local page_id help_dir help_file
    page_id="${1}"
    case "${page_id}" in
        '' | *[!A-Za-z0-9_-]*) return 4 ;;
    esac
    help_dir=$(CDPATH='' cd -P -- "${TESTLAB_VM_HOME}/../share/help" 2>/dev/null && pwd -P) || return 3
    help_file="${help_dir}/${page_id}.md"
    [ -f "${help_file}" ] || return 4
    cat "${help_file}"
    return 0
}
