#!/usr/bin/env bash
# @file: fnc.download-once.sh
# @brief: Downloads a file unless it already exists.
# @description: Downloads a file unless it already exists.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Downloads a file with curl unless it is already there.
# @arg: $1 - the URL.
# @arg: $2 - the file to write.
# @exitcode: 0 if the file exists afterwards, 1 if the download failed.
download_once() {
    local url file
    url="${1}"
    file="${2}"
    [ ! -f "${file}" ] || return 0
    curl --fail --location --silent --show-error --retry 3 --output "${file}.part" "${url}" || return 1
    mv "${file}.part" "${file}"
}
