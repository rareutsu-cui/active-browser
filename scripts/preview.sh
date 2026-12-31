#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sudo docker run --rm --pull=never \
  --name active-browser-preview \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e HUGO_CACHEDIR=/tmp/hugo-cache \
  -v "$PWD:/src" -w /src \
  -p 127.0.0.1:1314:1313 \
  --entrypoint hugo ghcr.io/gohugoio/hugo:v0.154.5 \
  server --bind 0.0.0.0 --port 1313 --baseURL http://127.0.0.1:1314/ --appendPort=false --liveReloadPort 1314 --buildDrafts --noHTTPCache
