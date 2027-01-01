# Contributing to arm-oci

Thank you for helping expand native `linux/arm64` container support across the open-source ecosystem!

`arm-oci` builds, smoke-tests, scans, and publishes hardened `linux/arm64` images to GitHub Container Registry (`ghcr.io`) for popular open-source projects that do not yet publish official ARM64 images.

## What Makes a Good Candidate?

Before suggesting or adding a project, please verify that it meets these criteria:

1. **No official `linux/arm64` image exists** on Docker Hub, GHCR, Quay, or the project's primary registry (check recent releases and manifest lists via `docker manifest inspect <image>`).
2. **Open-source license** that permits redistributing compiled binaries/container images.
3. **Maintained or widely used** project with a reproducible build path (source tarball, git tag, or official ARM64 release binary).
4. **Upstream ARM64 issue or PR exists** (see below).

## Upstream ARM64 Issues Policy

Every project in `arm-oci` links to an upstream ARM64 issue or PR in [`README.md`](README.md). This serves two purposes:
- It shows upstream maintainers there is real demand for official ARM64 images.
- It gives `arm-oci` a clear signal for when an image can be retired once upstream ships native ARM64 builds.

**How to handle the upstream issue:**
1. **Search first** in the upstream repository (and any separate Docker/packaging repo, e.g. `citusdata/docker` or `postgis/docker-postgis`) for `arm64` or `aarch64` across both open and closed issues/PRs.
2. **If an issue or PR already exists**, link it in your `arm-oci` issue or PR.
3. **If none exists**, open one manually on the upstream repository following their issue template.
   - **One-click helper:** If you open a **[Request New Project](../../issues/new?template=request-project.yml)** issue and leave the upstream issue field blank, our [`Project Request Helper`](.github/workflows/project-request-helper.yml) workflow will automatically comment with a direct search link and a pre-filled "New Issue" link for the upstream repo so you can submit it in two clicks under your own account.

> **Why we don't auto-create upstream issues with a bot:** Programmatically opening unsolicited issues on third-party repositories violates GitHub's Acceptable Use Policies (spam/automated bulk activity), bypasses upstream issue templates, and risks creating duplicates. Human-opened issues are ToS-compliant, respectful to maintainers, and much more likely to be acted upon.

### Built-In Maintenance Automation

To keep things seamless for both contributors and maintainers without violating GitHub's policies:
- **Contributor onboarding ([`project-request-helper.yml`](.github/workflows/project-request-helper.yml)):** Comments on new project requests with one-click upstream ARM64 search and pre-filled new-issue links.
- **Automated upstream monitoring ([`check-upstream-arm64.yml`](.github/workflows/check-upstream-arm64.yml)):** Runs weekly (read-only API checks) against every upstream issue/PR linked in [`README.md`](README.md) and opens a `[Retire]` tracking issue in `arm-oci` whenever an upstream issue closes or merges so maintainers know when official ARM64 images may be available.
- **Automated dependency & release updates ([`renovate.json`](renovate.json)):** Keeps upstream versions and base images current and automerges minor/patch/digest updates once CI smoke tests pass.

<details>
<summary>Optional template if you need to open an upstream ARM64 issue</summary>

```markdown
**Title:** Publish official `linux/arm64` container images

Hi maintainers!

Would it be possible to publish multi-arch (`linux/amd64` and `linux/arm64`) container images for `<project>`?

ARM64 servers (AWS Graviton, Ampere, Oracle Cloud, Apple Silicon dev environments, Raspberry Pi) are increasingly common, and native `linux/arm64` images avoid slow QEMU emulation.

GitHub Actions now offers free native `ubuntu-24.04-arm` / `ubuntu-26.04-arm` runners for public repositories, which makes multi-arch builds straightforward with `docker/build-push-action`.

Thanks for maintaining `<project>`!
```

</details>

---

## Two Ways to Contribute

### 1. Suggest a Project (No Code Required)

Open a **[Request New Project](../../issues/new?template=request-project.yml)** issue with:
- The upstream repository and current container image name
- A link to the upstream ARM64 issue or PR
- Any notes on build requirements or whether upstream already has an ARM64-compatible `Dockerfile`

### 2. Add a Project via Pull Request

Fork the repository, create a branch, and add a new folder under `projects/<project-name>/` (lowercase kebab-case).

#### Step 1: Choose a Build Mode

`arm-oci` supports two modes in [`.github/workflows/build.yml`](.github/workflows/build.yml):

##### Option A: Local `Dockerfile` (most common)

Use this when you need to customize the build for ARM64, harden the runtime image, strip telemetry, or package an official ARM64 release binary.

Create `projects/<name>/Dockerfile`:

```dockerfile
# renovate: datasource=github-releases depName=owner/repo extractVersion=^v(?<version>.*)$
ARG VERSION=1.2.3

FROM alpine:3.25 AS builder
ARG VERSION
# ... fetch source or binary and build ...

FROM scratch
# ... copy only runtime artifacts and CA certs ...
USER 65532:65532
ENTRYPOINT ["/my-app"]
```

Key rules:
- Place the `# renovate:` comment directly above `ARG VERSION=<version>` so Renovate can track new upstream releases automatically.
- Re-declare `ARG VERSION` inside any `FROM` stage that uses `${VERSION}`.
- Follow our **Security & Hardening Standards** below.

##### Option B: Upstream-Direct `config.yaml`

Use this when the upstream repository already has an ARM64-compatible, well-hardened `Dockerfile` and simply doesn't publish `linux/arm64` images.

Create `projects/<name>/config.yaml` (no `Dockerfile` in the folder):

```yaml
# renovate: datasource=github-releases depName=owner/repo extractVersion=^v(?<version>.*)$
version: "1.2.3"
mode: upstream
repo: owner/repo
ref: v${VERSION}
dockerfile: Dockerfile
context: .
```

#### Step 2: Add a Smoke Test (`projects/<name>/test.sh`)

Every project **must** include an executable `test.sh` that CI runs against the built `linux/arm64` image before scanning and pushing:

```bash
#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm "$IMAGE" --version)
echo "$output"
echo "$output" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+'
```

Make sure it is executable (`chmod +x projects/<name>/test.sh`) and does not depend on external network services.

#### Step 3: Security & Hardening Standards

All images in `arm-oci` should follow these practices:

- **Non-root by default:** Use `USER 65532:65532` or `USER 1000:1000`. If an official base image entrypoint must start as root solely to fix volume permissions and drop privileges (e.g., `postgres` via `gosu`), document why in a comment.
- **Minimal runtime footprint:** Use multi-stage builds and `scratch`, `alpine`, or `-slim` final stages. Clean up package manager caches (`--no-cache` / `rm -rf /var/lib/apt/lists/*`).
- **Verify downloads:** Use `curl -fsSL` and verify `sha256sum` checksums when upstream provides them (see [`projects/kustomize/Dockerfile`](projects/kustomize/Dockerfile)).
- **No hidden telemetry:** Omit optional telemetry wrappers (such as Scarf).
- **Clean Trivy scan:** CI runs Trivy for `CRITICAL` and `HIGH` vulnerabilities (`ignore-unfixed: true`). Prefer current supported base images.

#### Step 4: Configure Renovate (if needed)

The custom regex managers in [`renovate.json`](renovate.json) automatically pick up `# renovate:` comments above `ARG VERSION=` (in `Dockerfile`) and `version:` (in `config.yaml`).

If your project requires pinning a runtime or builder base image to a specific major/minor version (for example, legacy Node or Python compatibility), add a targeted entry under `packageRules` in [`renovate.json`](renovate.json) with a clear `description`.

#### Step 5: Update `README.md`

Add your project in **alphabetical order** to the **Available Images** table in [`README.md`](README.md):

```markdown
| **my-project** | [owner/repo](https://github.com/owner/repo) | [#123](https://github.com/owner/repo/issues/123) | `1.2.3` | `docker pull ghcr.io/ryzenpay/my-project:latest` |
```

#### Step 6: Test Locally & Open a PR

If you have Docker Buildx with ARM64 support (native ARM64 host or QEMU/binfmt):

```bash
docker buildx build --platform linux/arm64 --load -t test/<name>:local projects/<name>
./projects/<name>/test.sh test/<name>:local
```

Open a Pull Request! CI will automatically build only your changed project on a native `ubuntu-26.04-arm` runner, run `test.sh`, and scan the image with Trivy. Images are only pushed to GHCR after merge to `main`.

---

## Retiring Images When Upstream Adds ARM64

If an upstream project starts publishing official `linux/arm64` images, please open an **[Upstream Now Supports ARM64](../../issues/new?template=upstream-supported.yml)** issue (or wait for the weekly [`check-upstream-arm64.yml`](.github/workflows/check-upstream-arm64.yml) monitor to flag it).

**Maintainer retirement steps:**
1. Verify official `linux/arm64` support via `docker manifest inspect <official-image>`.
2. Run the **[`Retire Project`](.github/workflows/retire-project.yml)** workflow (`workflow_dispatch`) with the project name and official replacement image. This wraps the current `:latest` image with a lightweight static binary that prints a deprecation notice to `stderr` on startup and `exec`s the original entrypoint (working even on `FROM scratch` images), and adds a deprecation OCI description label — while leaving all historical versioned tags intact.
3. Open a PR that deletes `projects/<name>/`, removes any project-specific pin in [`renovate.json`](renovate.json), and moves the project from **Available Images** to **Retired Images** in [`README.md`](README.md).
