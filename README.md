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

| Project | Upstream | Upstream ARM64 Issue / PR | Current Version | Pull Command |
| :--- | :--- | :--- | :--- | :--- |
| **artillery** | [artilleryio/artillery](https://github.com/artilleryio/artillery) | [#2532](https://github.com/artilleryio/artillery/issues/2532) | `2.0.34` | `docker pull ghcr.io/arm-oci/artillery:latest` |
| **asynqmon** | [hibiken/asynqmon](https://github.com/hibiken/asynqmon) | [#292](https://github.com/hibiken/asynqmon/issues/292) | `0.7.1` | `docker pull ghcr.io/arm-oci/asynqmon:latest` |
| **bookkeeper** | [apache/bookkeeper](https://github.com/apache/bookkeeper) | [#3658](https://github.com/apache/bookkeeper/pull/3658) | `4.18.1` | `docker pull ghcr.io/arm-oci/bookkeeper:latest` |
| **citus** | [citusdata/citus](https://github.com/citusdata/citus) | [#309](https://github.com/citusdata/docker/issues/309) | `15.0.0` | `docker pull ghcr.io/arm-oci/citus:latest` |
| **druid** | [apache/druid](https://github.com/apache/druid) | [#11820](https://github.com/apache/druid/issues/11820) | `39.0.0` | `docker pull ghcr.io/arm-oci/druid:latest` |
| **kustomize** | [kubernetes-sigs/kustomize](https://github.com/kubernetes-sigs/kustomize) | [#5729](https://github.com/kubernetes-sigs/kustomize/issues/5729) | `5.8.3` | `docker pull ghcr.io/arm-oci/kustomize:latest` |
| **mailhog** | [mailhog/MailHog](https://github.com/mailhog/MailHog) | [#378](https://github.com/mailhog/MailHog/pull/378) | `1.0.1` | `docker pull ghcr.io/arm-oci/mailhog:latest` |
| **mattermost** | [mattermost/mattermost](https://github.com/mattermost/mattermost) | [#33799](https://github.com/mattermost/mattermost/issues/33799) | `11.7.18` | `docker pull ghcr.io/arm-oci/mattermost:latest` |
| **mediacms** | [mediacms-io/mediacms](https://github.com/mediacms-io/mediacms) | [#1565](https://github.com/mediacms-io/mediacms/pull/1565) | `9.10.3` | `docker pull ghcr.io/arm-oci/mediacms:latest` |
| **mongo-gui** | [arunbandari/mongo-gui](https://github.com/arunbandari/mongo-gui) | [#135](https://github.com/arunbandari/mongo-gui/issues/135) | `0.0.21` | `docker pull ghcr.io/arm-oci/mongo-gui:latest` |
| **overleaf** | [overleaf/overleaf](https://github.com/overleaf/overleaf) | [#127](https://github.com/overleaf/toolkit/issues/127) | `6.4.2` | `docker pull ghcr.io/arm-oci/overleaf:latest` |
| **pastefy** | [interaapps/pastefy](https://github.com/interaapps/pastefy) | [#133](https://github.com/interaapps/pastefy/pull/133) | `7.2.7` | `docker pull ghcr.io/arm-oci/pastefy:latest` |
| **pgrouting** | [pgRouting/docker-pgrouting](https://github.com/pgRouting/docker-pgrouting) | [#57](https://github.com/pgRouting/docker-pgrouting/issues/57) | `17.4` | `docker pull ghcr.io/arm-oci/pgrouting:latest` |
| **postgis** | [postgis/docker-postgis](https://github.com/postgis/docker-postgis) | [#216](https://github.com/postgis/docker-postgis/issues/216) | `17.4` | `docker pull ghcr.io/arm-oci/postgis:latest` |
| **prism** | [stoplightio/prism](https://github.com/stoplightio/prism) | [#2657](https://github.com/stoplightio/prism/issues/2657) | `5.16.0` | `docker pull ghcr.io/arm-oci/prism:latest` |
| **spectral** | [stoplightio/spectral](https://github.com/stoplightio/spectral) | [#2636](https://github.com/stoplightio/spectral/issues/2636) | `6.17.1` | `docker pull ghcr.io/arm-oci/spectral:latest` |
| **swagger-converter** | [swagger-api/swagger-converter](https://github.com/swagger-api/swagger-converter) | [#95](https://github.com/swagger-api/swagger-converter/pull/95) | `1.0.5` | `docker pull ghcr.io/arm-oci/swagger-converter:latest` |
| **taiga-back** | [taigaio/taiga-back](https://github.com/taigaio/taiga-back) | [#126](https://github.com/taigaio/taiga-docker/issues/126) | `6.10.2` | `docker pull ghcr.io/arm-oci/taiga-back:latest` |
| **tooljet** | [ToolJet/ToolJet](https://github.com/ToolJet/ToolJet) | [#9867](https://github.com/ToolJet/ToolJet/issues/9867) | `4.0.20-lts` | `docker pull ghcr.io/arm-oci/tooljet:latest` |
| **traefik-jwt-decode** | [SimonSchneider/traefik-jwt-decode](https://github.com/SimonSchneider/traefik-jwt-decode) | [#44](https://github.com/SimonSchneider/traefik-jwt-decode/issues/44) | `0.0.44` | `docker pull ghcr.io/arm-oci/traefik-jwt-decode:latest` |

## Retired Images

Once an upstream project publishes official `linux/arm64` images, its `projects/<name>/` folder is removed from this repository and `:latest` is updated to print a startup deprecation notice pointing to the official image (existing versioned tags remain pullable so pinned deployments do not break).

| Project | Official Replacement Image | Upstream Reference |
| :--- | :--- | :--- |
| *(None yet)* | — | — |

## License

The packaging files, Dockerfiles, workflows, and scripts in this repository are licensed under the [MIT License](LICENSE). Each container image remains governed by its respective upstream open-source license.
