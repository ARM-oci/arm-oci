#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm "$IMAGE" --help 2>&1 || true)
echo "$output" | head -n 10
echo "$output" | grep -qi "smtp-bind-addr"
