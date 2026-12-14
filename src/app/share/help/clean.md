# clean-artifacts

Remove everything image-build and image-push left in `artifacts/`, so the project is back to its source files only.

## Usage

```bash
./clean-artifacts
```

It empties `artifacts/` but keeps `artifacts/.gitkeep`, and prints what it removed. Nothing outside `artifacts/` is touched, so `.env` stays. Do not run it while a build is running. image-push removes its own local podman copy of the image, so `clean-artifacts` does not need to.
