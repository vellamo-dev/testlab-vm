# image-check

Check that the published images on quay.io/vellamo/testlab-vm exist and are recent.

## Usage

```bash
./image-check
```

It looks up `fedora-<version>-x86_64` and `fedora-<version>-aarch64` for the Fedora version that image-build uses, through quay.io's public tag list. It needs only `curl`, and no login or `.env`.
For each tag it prints when it was pushed. A missing tag, or one pushed more than 7 days ago, gets a warning with the commands that publish a fresh one. Each image is built on a machine of its own CPU type. If quay.io cannot be reached, it says that the check was skipped.
It ends with 0 when both images are fine, 3 when one is missing or old, and 2 when quay.io could not be reached.
