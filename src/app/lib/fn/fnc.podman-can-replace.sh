#!/usr/bin/env bash
# @file: fnc.podman-can-replace.sh
# @brief: Tells whether this podman can replace an artifact tag.
# @description: Tells whether this podman can replace an artifact tag.
# @source-dir: src/app/lib/fn
# @dest-dir: lib/fn
# @group: fn
# @category: helper
# @license: AGPL-3.0-or-later
# @license-url: https://github.com/vellamo-dev/testlab-vm/blob/HEAD/LICENSE
# @author: Vellamo.fyi
# @copyright: Copyright (c) 2026 Vellamo.fyi

# @description: Tells whether podman artifact add has --replace, which image-push needs and which came with podman 5.7. Only reads podman's help, so it never starts or reaches the podman machine.
# @exitcode: 0 if --replace is supported, 1 otherwise.
podman_can_replace() {
    local artifact_add_help
    artifact_add_help=$(podman artifact add --help 2>&1) || true
    case "${artifact_add_help}" in
        *--replace*) return 0 ;;
    esac
    return 1
}
