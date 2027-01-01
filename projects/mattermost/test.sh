#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm "$IMAGE" /mattermost/bin/mattermost version)
echo "$output"
echo "$output" | grep -Eq 'Version:\s*[0-9]+\.[0-9]+\.[0-9]+'
