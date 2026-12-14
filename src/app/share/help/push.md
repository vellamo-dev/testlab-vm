# image-push

Push the built image to quay.io/vellamo/testlab-vm as `fedora-<version>-<arch>`, which each push overwrites.

## Usage

```bash
./image-push
```

It reads the image from `artifacts/images/`, wherever you run it from. It needs podman 5.7 or newer and a private settings file `.env` in the project root with `QUAY_USERNAME` (a quay.io robot account) and `QUAY_TOKEN`. Copy `.env.example` to `.env`, fill in both, and make it readable only by you with `chmod 600 .env`; image-push warns if other users can read or change it. image-push logs in with them itself, so no `podman login` is needed, and the token is passed through a pipe and never shown. A different file can be named in `TESTLAB_VM_ENV_FILE`.
On macOS podman runs in a Linux virtual machine. If that machine is stopped, image-push starts it and leaves it running. If you have no machine yet, create one once with `podman machine init`.
podman keeps a local copy of the image while it uploads it. image-push removes that copy afterwards, whether the upload worked or not, so nothing is left in podman's store.
image-push prints one line per step: starting the podman machine if it was stopped, logging in to quay.io, preparing the image, and uploading it with the elapsed time. At the end it prints the tag it pushed, how long the push took, and the digest, which you can match on quay.io. If image-push started the podman machine, a last line says that it is still running.
