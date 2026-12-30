#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sudo docker run --rm --pull=never --network none \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e HUGO_CACHEDIR=/tmp/hugo-cache \
  -v "$PWD:/src" -w /src \
  --entrypoint hugo ghcr.io/gohugoio/hugo:v0.154.5 \
  --minify --panicOnWarning
