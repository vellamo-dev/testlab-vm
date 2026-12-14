# Coding style

testlab-vm follows [testlab's coding rules](https://github.com/vellamo-dev/testlab/blob/HEAD/docs/coding.md). Where neither says anything, normal good Bash practice applies.

## Exceptions

These are the only differences from testlab's rules.

- **Commands:** there are four executable root commands, `image-build`, `image-push`, `image-check` and `clean-artifacts`, instead of one entry script and a dispatcher. Each is a short wrapper with a header and one `exec bash .../cli/cmd.<name>.sh "$@"` line, and they are the only executable files. Each `cmd.` file runs itself through `run_command` when it is executed directly. prepare-project has no root file: it is only `src/app/lib/cli/cmd.prepare-project.sh`, run with `bash`, so it works in a copy that lost the executable bits.
- **Exit codes:** 0 done, 1 unexpected error, 2 cannot run here, 3 the build, push or image check failed, 4 usage error. Use `exit_code <name>` instead of a bare number.
- **Bash version:** the code runs on macOS `/bin/bash` 3.2 as well as Fedora's Bash 5.
- **Files written:** image-build, image-push and `clean-artifacts` write or remove files only under `artifacts/`: downloads and the install log in `artifacts/cache/<version>-<arch>/`, the finished image in `artifacts/images/`, and temporary folders made by `make_work_dir` under `artifacts/work/`, which are removed when the command ends. `clean-artifacts` empties `artifacts/` except `artifacts/.gitkeep`. image-push removes podman's local copy of the artefact after the upload. image-check writes nothing. `cmd.prepare-project.sh` writes nothing; it only sets mode 755 on the four root commands and mode 600 on `.env`.
