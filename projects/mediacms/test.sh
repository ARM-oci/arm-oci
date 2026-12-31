#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c 'python3 --version && ffmpeg -version | head -n 1 && test -x /usr/local/bin/qt-faststart && /home/mediacms.io/bento4/bin/mp4info --help 2>&1 | head -n 3'
