# VMs for TestLab

![VM](./docs/img/testlab-vm-images.webp)

Ready-made Fedora virtual machines for TestLab. Each image is a clean, minimal Fedora install, like the plain images that cloud providers offer, so every test starts from the same blank machine.

## What's inside

- Fedora 45 minimal install
- cloud-init, which creates the user on first boot
- QEMU guest agent, vim and htop
- Nothing else: no podman, Cockpit or firewall, and root login is locked

## Where to get them

The images are on quay.io at `quay.io/vellamo/testlab-vm`:

- `fedora-45-aarch64` for Macs (Lima)
- `fedora-45-x86_64` for Linux (QEMU/KVM)

You only need the rest of this page if you build the images yourself.

## What you need

- QEMU and its UEFI firmware: `brew install qemu` on a Mac, `sudo dnf install qemu-system-x86 qemu-img edk2-ovmf` on Fedora x86_64, `sudo dnf install qemu-system-aarch64 qemu-img edk2-aarch64` on Fedora aarch64
- podman 5.7 or newer, only for pushing. On a Mac, image-push starts the podman machine if it is stopped. If you have no machine yet, create one with `podman machine init`.

## Prepare a new copy

Makes the commands executable, makes `.env` readable only by you if it exists, and checks that this machine has everything needed to build and push.

```bash
bash src/app/lib/cli/cmd.prepare-project.sh
```

## Build an image

Installs Fedora unattended and saves the image in `artifacts/images/`. It builds for the CPU type of the machine you run it on.

```bash
./image-build
```

## Push it to quay.io

First, once only, copy the settings file, then open `.env` and fill in your quay.io robot account in `QUAY_USERNAME` and its token in `QUAY_TOKEN`. Git ignores `.env`, so your token stays on your machine.

```bash
cp .env.example .env
```

Make the file readable only by you:

```bash
chmod 600 .env
```

Then push. This replaces the image that is on quay.io now.

```bash
./image-push
```

## Check the published images

Checks that both images for the current Fedora version are on quay.io and were pushed within the last 7 days. It needs no login.

```bash
./image-check
```

## Clean up

Removes everything that image-build and image-push left in `artifacts/`. Your `.env` is not touched.

```bash
./clean-artifacts
```

## More help

`bash src/app/lib/cli/cmd.prepare-project.sh --help`, `./image-build --help`, `./image-push --help`, `./image-check --help` and `./clean-artifacts --help` explain each command. Everything that goes into the image is defined in `src/app/lib/kickstarts/fedora-45.ks`.
