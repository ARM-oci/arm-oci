## Summary

<!-- Briefly describe what this PR adds or changes (e.g., adds `linux/arm64` build for `<project>` v1.2.3, or fixes runtime issue in `<project>`). -->

- **Project:** <!-- e.g., `projects/<name>` -->
- **Upstream Repository:** <!-- https://github.com/owner/repo -->
- **Upstream ARM64 Issue / PR:** <!-- https://github.com/owner/repo/issues/123 -->
- **Build Mode:** <!-- `local` (Dockerfile) or `upstream` (config.yaml) -->
- **Related `arm-oci` Issue:** <!-- Closes #123 (if applicable) -->

## Checklist

### Required for New Projects
- [ ] Confirmed upstream does not publish official `linux/arm64` images
- [ ] Linked an existing (or manually opened) upstream ARM64 issue/PR
- [ ] Added `projects/<name>/Dockerfile` (local mode) **or** `projects/<name>/config.yaml` (upstream-direct mode)
- [ ] Added `# renovate:` annotation above `ARG VERSION=` (or `version:` in `config.yaml`) matching `renovate.json`
- [ ] Added an executable `projects/<name>/test.sh` smoke test (`chmod +x`)
- [ ] Updated the **Available Images** table in `README.md` in alphabetical order

### Security & Quality
- [ ] Uses multi-stage build and minimal runtime base (`scratch`, `alpine`, or `-slim`) with no leftover build tools or package caches
- [ ] Runs as a non-root user (`USER 65532:65532` or `USER 1000:1000`), or documents why root-to-drop-privileges entrypoint is required
- [ ] Downloads verified via checksums where upstream provides them; optional telemetry wrappers omitted
- [ ] Added any required runtime version pin to `renovate.json` (if applicable)

## Testing Notes

<!-- Optional: paste local `docker buildx build` / `test.sh` output or any caveats reviewers should know. -->
