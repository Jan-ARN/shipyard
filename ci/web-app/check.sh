#!/bin/bash
# Runs the web-app scaffold's own checks on a copy of profiles/web-app/files, as a fresh project would.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT

cp -R "$here/../../skills/create-project/profiles/web-app/files/." "$project"
ln -s "$here/node_modules" "$project/node_modules"
cp "$here/package.json" "$project"
cd "$project"
git init -q

export PATH="$here/node_modules/.bin:$PATH"
biome lint --error-on-warnings .
tsc -p tsconfig.json
vitest run
node scripts/check-exports.ts
