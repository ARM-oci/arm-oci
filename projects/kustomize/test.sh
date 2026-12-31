#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm "$IMAGE" version)
echo "kustomize version: $output"
echo "$output" | grep -qi "v"
