# prepare-project

Prepare a fresh copy of the project on a new machine: make the commands executable, limit `.env` to you, and check that this machine can build and push.

## Usage

```bash
bash src/app/lib/cli/cmd.prepare-project.sh
```

Run it with `bash` from the project folder. It has no root command and is not executable itself, so it works in a copy that lost the executable bits. It changes only file modes: `chmod 755` on `image-build`, `image-push`, `image-check` and `clean-artifacts`, which a copied project can lose, and `chmod 600` on `.env` if it exists and other users can read or change it. It installs nothing, never uses sudo, and never reads what is in `.env` for this.
It then checks what image-build needs: `qemu-system-<arch>`, `qemu-img`, `curl`, `cpio`, `gzip`, UEFI firmware, and on Linux read and write access to `/dev/kvm`. Each missing item is an error with the command that installs it on this machine.
Then it checks what image-push needs, as warnings only: podman 5.7 or newer, on macOS a podman machine (it only looks, and does not start it), and `.env` with `QUAY_USERNAME` and `QUAY_TOKEN`. The values are never shown. If `.env` cannot be set to mode 600, that is a warning too.
Each check prints one line, and the last line says whether this machine is ready to build and to push. It ends with 0 when building is possible, even with push warnings, and 2 when a build check failed.
