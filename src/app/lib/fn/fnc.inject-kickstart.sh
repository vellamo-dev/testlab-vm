#!/usr/bin/env bash
# @file: fnc.inject-kickstart.sh
# @brief: Writes an initrd with a kickstart file appended to it.
# @description: Writes an initrd with a kickstart file appended to it.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Appends a gzip'd cpio archive holding the kickstart file to an initrd, which the installer reads as inst.ks=file:/<name>.
# @arg: $1 - the kickstart file.
# @arg: $2 - the installer initrd.img.
# @arg: $3 - the initrd file to write.
# @exitcode: 0 on success, 1 if the archive or the new initrd cannot be written.
inject_kickstart() {
    local kickstart_file initrd_file output_file work_dir
    kickstart_file="${1}"
    initrd_file="${2}"
    output_file="${3}"
    work_dir=$(make_work_dir kickstart) || return 1
    cp "${kickstart_file}" "${work_dir}/" || { rm -rf "${work_dir}"; return 1; }
    # Pack the one file as a newc cpio archive, which both bsdcpio and GNU cpio write.
    (cd "${work_dir}" && printf '%s\n' "${kickstart_file##*/}" | cpio -o -H newc 2>/dev/null | gzip >ks.cpio.gz) || { rm -rf "${work_dir}"; return 1; }
    cat "${initrd_file}" "${work_dir}/ks.cpio.gz" >"${output_file}" || { rm -rf "${work_dir}"; return 1; }
    rm -rf "${work_dir}"
}
