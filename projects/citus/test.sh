#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c 'postgres --version && ls /usr/share/postgresql/17/extension/citus.control /usr/share/postgresql/17/extension/hll.control /usr/share/postgresql/17/extension/topn.control && ls /usr/lib/postgresql/17/lib/citus.so /usr/lib/postgresql/17/lib/hll.so /usr/lib/postgresql/17/lib/topn.so'
