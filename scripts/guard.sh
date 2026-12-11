#!/usr/bin/env bash
# Checks that this repository can't be used to take over the server Disco runs on.
# Disco deploys every push to main with root-equivalent rights, so main only accepts
# pull requests that pass this check.
set -euo pipefail
fail=0

# 1. No symlinks anywhere. Disco copies static files with symlinks followed, so a
#    symlink in public/ could publish files from the server.
links=$(git ls-files -s | awk '$1 == "120000" { print $4 }')
if [ -n "$links" ]; then
  echo "error: symlinks are not allowed:"; echo "$links"; fail=1
fi

# 2. disco.json: only the static site, from public/, with no swarm parameters,
#    published ports or other services.
expected='{"version":"1.0","services":{"web":{"type":"static","publicPath":"public"}}}'
actual=$(jq -cS . disco.json)
if [ "$actual" != "$(echo "$expected" | jq -cS .)" ]; then
  echo "error: disco.json changed. It must stay exactly:"; echo "$expected" | jq .; fail=1
fi

# 3. No Dockerfile: this site has no build step.
dockerfiles=$(git ls-files | grep -iE '(^|/)(Dockerfile|Containerfile)[^/]*$' || true)
if [ -n "$dockerfiles" ]; then
  echo "error: Dockerfiles are not allowed in this repository:"; echo "$dockerfiles"; fail=1
fi

[ "$fail" -eq 0 ] && echo "guard: ok"
exit "$fail"
