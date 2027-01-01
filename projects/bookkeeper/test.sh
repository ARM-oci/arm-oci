#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'java -version 2>&1; /opt/bookkeeper/bin/bookkeeper help 2>&1 || true')
echo "$output" | head -n 15
echo "$output" | grep -qi 'bookkeeper'
