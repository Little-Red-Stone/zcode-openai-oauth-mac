#!/bin/sh
set -eu
cd "$(dirname "$0")"

node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 18 ? 0 : 1)' || {
  echo "[FAIL] Node.js 18 or later is required." >&2
  exit 1
}

if ! node -e 'const p=require("./package.json"); process.exit(require("./node_modules/@electron/asar/package.json").version === p.dependencies["@electron/asar"] ? 0 : 1)' 2>/dev/null; then
  command -v npm >/dev/null 2>&1 || {
    echo "[FAIL] npm is required to install the patch dependency." >&2
    exit 1
  }
  echo "Installing locked patch dependency..."
  npm ci --no-audit --no-fund
fi

exec node patch.js "$@"
