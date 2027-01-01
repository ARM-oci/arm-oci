#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
output=$(docker run --rm --entrypoint python "$IMAGE" -c 'import django, taiga; print(django.get_version())')
echo "Django version: $output"
echo "$output" | grep -Eq '^[0-9]+\.[0-9]+'
