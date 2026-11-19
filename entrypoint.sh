#!/bin/bash
set -euo pipefail

cd /app

# Reinstall when the bind-mounted dependencies were built for a different runtime
# or when the package manifest or lockfile has changed.
dependency_hash() {
  {
    sha256sum package.json package-lock.json &&
      node -p '[process.version, process.platform, process.arch].join(" ")' &&
      npm --version
  } | sha256sum | cut -d ' ' -f 1
}

marker="node_modules/.dependency-hash"
if [ ! -f "$marker" ] || [ "$(dependency_hash)" != "$(cat "$marker")" ]; then
  echo "[entrypoint] Installing/updating node_modules..."
  rm -f -- "$marker"
  npm install --include=dev
  npm ls --include=dev --depth=0 >/dev/null
  dependency_hash > "$marker"
else
  echo "[entrypoint] node_modules up to date, skipping npm install."
fi

# Execute the CMD passed to the container (e.g. npm run dev)
exec "$@"
