# agents.md

testlab-vm builds small, blank Fedora virtual machine images and pushes them to quay.io/vellamo/testlab-vm.

## Confirm you read this

Start your first reply with: "Read agents.md (testlab-vm)." Then say which use case below applies. If it's unclear, ask.

## Read first

- [readme.md](./readme.md): what testlab-vm is and how to use it
- [docs/coding.md](./docs/coding.md): coding rules and the exceptions from testlab's rules

## Purpose first

- Built for people first. If a change doesn't help the people who use or maintain it, don't make it.
- The rules in these docs are rules, not suggestions.
- Don't report something as verified unless you ran it.
- Do what was asked. Propose extras instead of adding them.

## Use cases

**Editing code or docs:** follow [docs/coding.md](./docs/coding.md), and ask before you choose if it has no rule. Change only what was asked, and propose anything extra first. Temporary work files go in `artifacts/work/<task>/`. Run the checks below before you report.

**Project summary:** read only, don't change anything. Use [readme.md](./readme.md) and [docs/](./docs/) as the source of truth, and don't guess at things they don't cover.

**Quality review and analysis:** judge the project by what it sets out to do ([readme.md](./readme.md)). A missing tool, file or practice is not a flaw in itself; report it only if you can show a real problem it causes here. Back each finding with a file and line and say what actually goes wrong. Say what's fact (read in the code) and what's opinion.

## Safety

- Never open or print `.env` or tokens.
- Don't run `./image-push` or `podman login` unless asked.
- `./image-build` takes minutes and starts a VM. The user runs it unless asked.
- Nothing is written outside `artifacts/`.

## Checks

Run from the project folder. ShellCheck over all shell files and the four root commands:

```bash
shellcheck -x -S style --source-path=SCRIPTDIR image-build image-push image-check clean-artifacts src/app/lib/cli/*.sh src/app/lib/core/*.sh src/app/lib/fn/*.sh
```

Bash 3.2 syntax check:

```bash
for f in image-build image-push image-check clean-artifacts src/app/lib/cli/*.sh src/app/lib/core/*.sh src/app/lib/fn/*.sh; do /bin/bash -n "$f" || echo "FAIL $f"; done
```
