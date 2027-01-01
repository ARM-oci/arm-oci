#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm "$IMAGE" --version)
echo "artillery version:"
echo "$output"
echo "$output" | grep -Eq '[0-9]+\.[0-9]+\.[0-9]+'
