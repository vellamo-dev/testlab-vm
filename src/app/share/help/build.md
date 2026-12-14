# image-build

Install Fedora unattended with QEMU and write `artifacts/images/fedora-<version>-<arch>.qcow2` in the project folder.

## Usage

```bash
./image-build
```

The Fedora version comes from the newest `fedora-<version>.ks` kickstart file, and the CPU type from this machine. It needs `qemu-system-<arch>`, `qemu-img`, UEFI firmware, `curl`, `cpio` and `gzip`, and runs with hvf on macOS and kvm on Linux, where it needs to be read and write access to `/dev/kvm`. It takes 10 to 30 minutes, because the installer downloads about 1 GB, and it is stopped after 90 minutes. While it runs, image-build shows the current stage, the disk size and the elapsed time: one line that updates in place in a terminal, or one line per stage otherwise. The installer downloads and its output go to `artifacts/cache/<version>-<arch>/`, and the output is in `install.log` there. Everything image-build writes stays inside the project's `artifacts/` folder.
