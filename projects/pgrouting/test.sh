#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c \
  'postgres --version && ls /usr/share/postgresql/*/extension/postgis.control /usr/share/postgresql/*/extension/pgrouting.control'
