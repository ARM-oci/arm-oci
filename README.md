# arm-oci

A GitHub-native monorepo that automatically builds, smoke-tests, scans, and publishes `linux/arm64` Docker images to GitHub Container Registry (`ghcr.io`) for popular open-source projects that lack official ARM64 container images.


## Up To Date
Uses the [Renovate GitHub App](https://github.com/apps/renovate) to create PR's and stay up to date.

## Security Practices

Images built in `arm-oci` follow standard container hardening practices:

- **Non-root by default:** Application containers run as an unprivileged user (`USER 1000:1000` or `USER 65532:65532`)
- **Minimal runtime footprint:** Multi-stage builds strip compilers, build toolchains, and package caches from final images (`scratch`, `alpine`, or `-slim` runtimes).
- **Supply-chain attestations & scanning:** Every build runs a smoke test (`test.sh`), scans with **Trivy** (`CRITICAL`/`HIGH`), and publishes OCI **SBOM** and **SLSA provenance** attestations alongside each image.
- **No hidden telemetry:** Upstream telemetry wrappers (e.g., Scarf in Spectral) are omitted.

## Available Images

Check out [our website](https://arm-oci.github.io/) for the full list of available images.

## Retired Images

Once an upstream project publishes official `linux/arm64` images, its `projects/<name>/` folder is removed from this repository and `:latest` is updated to print a startup deprecation notice pointing to the official image (existing versioned tags remain pullable so pinned deployments do not break).

| Project | Official Replacement Image | Upstream Reference |
| :--- | :--- | :--- |
| *(None yet)* | — | — |

## License

The packaging files, Dockerfiles, workflows, and scripts in this repository are licensed under the [MIT License](LICENSE). Each container image remains governed by its respective upstream open-source license.
