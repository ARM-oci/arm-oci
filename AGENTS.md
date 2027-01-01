# AGENTS.md

Guidance for AI coding agents working in `arm-oci`.

## Project Goal

`arm-oci` is a GitHub-native monorepo that builds, smoke-tests, scans, and publishes hardened `linux/arm64` OCI images to GitHub Container Registry (`ghcr.io`) for open-source projects that do not yet publish official ARM64 images.

## Repository Layout

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/        # Structured issue forms (project request, image bug, upstream supported)
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       ├── build.yml                  # Dynamic matrix build, smoke test, Trivy scan, GHCR push + SBOM/SLSA
│       ├── project-request-helper.yml # Posts one-click upstream search & pre-filled issue links on new requests
│       ├── check-upstream-arm64.yml   # Weekly read-only check of upstream ARM64 issues/PRs in README.md
│       └── retire-project.yml         # Manual workflow to publish a deprecated :latest startup-warning image
├── projects/
│   └── <project-name>/
│       ├── Dockerfile         # Required for local mode (default)
│       ├── config.yaml        # Optional; required for upstream-direct mode
│       └── test.sh            # Required smoke test script (executable)
├── renovate.json              # Renovate config + custom regex managers for VERSION tracking
└── README.md                  # Available Images table (kept alphabetically sorted)
```

## Build Modes (`.github/workflows/build.yml`)

The `discover` job inspects changed directories under `projects/<name>/` and builds each changed project natively on `ubuntu-26.04-arm`.

1. **Local mode (default when `projects/<name>/Dockerfile` exists)**
   - Put `Dockerfile` and `test.sh` in `projects/<name>/`.
   - Define `ARG VERSION=<version>` at the top of `Dockerfile` with a `# renovate:` annotation immediately above it.
   - Re-declare `ARG VERSION` inside each `FROM` stage that references `${VERSION}`.

2. **Upstream-direct mode (`projects/<name>/config.yaml`, no local `Dockerfile`)**
   - Use when upstream already maintains an ARM64-compatible `Dockerfile` and simply lacks published `linux/arm64` images.
   - Supported keys in `config.yaml` (parsed by `parse_simple_yaml` in `build.yml` — keep flat `key: value` pairs, no nested YAML):
     - `version` (required; place `# renovate:` comment directly above it)
     - `mode`: `upstream` (default if no local `Dockerfile`)
     - `repo`: `owner/repo` (required)
     - `ref`: git ref to check out (defaults to `version`; supports `${VERSION}`, e.g. `v${VERSION}`)
     - `dockerfile`: path to Dockerfile in upstream repo (default: `Dockerfile`)
     - `context`: build context path in upstream repo (default: `.`)

## Required Conventions When Adding a Project

1. **Directory naming**: lowercase kebab-case under `projects/<name>/` matching the published GHCR image name.
2. **Renovate annotation**:
   - Must match the regex in `renovate.json` (`customManagers`):
     ```dockerfile
     # renovate: datasource=github-releases depName=owner/repo extractVersion=^v(?<version>.*)$
     ARG VERSION=1.2.3
     ```
     Supported datasources include `github-releases`, `github-tags`, `docker`, `npm`, `pypi`, etc. Optional `extractVersion=...` and `versioning=...` are supported.
   - If a project requires pinning a base image major/minor version (e.g., legacy Node/Python/Postgres), add a targeted `packageRules` entry in `renovate.json` with a clear `description`.
3. **Security & image hardening**:
   - Use multi-stage builds and minimal final bases (`scratch`, `alpine`, or `-slim`). Never ship compilers or package caches (`rm -rf /var/lib/apt/lists/*` or `apk add --no-cache`).
   - Run as non-root (`USER 65532:65532` or `USER 1000:1000`) unless the official base entrypoint intentionally starts as root to drop privileges (e.g. `postgres` via `gosu` — document this in a comment).
   - Verify checksums (`sha256sum -c`) when downloading prebuilt binaries if upstream publishes them.
   - Strip optional/hidden telemetry wrappers (e.g., Scarf) when packaging.
   - Ensure `curl` uses `-fsSL` and `set -eux` / `set -euo pipefail` in shell blocks.
4. **Smoke test (`projects/<name>/test.sh`)**:
   - Must start with `#!/usr/bin/env bash` and `set -euo pipefail`.
   - Receives the built image reference as `$1` (e.g., `test/<project>:<version>`).
   - Must validate the binary/runtime actually executes on `linux/arm64` (e.g., `--version`, `--help`, extension presence, or startup check) without requiring external network services.
   - Mark executable (`chmod +x projects/<name>/test.sh`).
5. **`README.md` table**:
   - Add the new project in **alphabetical order** to the `Available Images` table in `README.md`, including the upstream repo link, upstream ARM64 issue/PR link, current version, and `docker pull ghcr.io/ryzenpay/<name>:latest` command.

## Local Verification

When Docker Buildx with ARM64 support (native ARM64 or binfmt/QEMU) is available:

```bash
docker buildx build --platform linux/arm64 --load -t test/<name>:local projects/<name>
bash projects/<name>/test.sh test/<name>:local
```

You can also validate that `.github/workflows/build.yml` discovers the project cleanly by checking that `ARG VERSION=` (or `config.yaml` `version:`) parses without error and that `renovate.json` remains valid JSON (`python3 -m json.tool renovate.json`).

## Boundaries & Guardrails

- **Never modify `.github/workflows/build.yml` unless explicitly asked** — changes to `build.yml` trigger a full-matrix rebuild of every project.
- **Never automate opening issues or PRs on third-party upstream repositories.** Doing so risks violating GitHub's Acceptable Use Policies (unsolicited automated activity). Upstream ARM64 issues must be searched for and opened manually by humans.
- **Do not weaken security defaults** (e.g., do not remove Trivy scanning, SBOM/provenance attestations, or non-root users without documented justification).
- **Keep `README.md` versions in sync** when manually bumping a project's `VERSION`.
