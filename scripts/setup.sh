#!/usr/bin/env bash
# Clone and build the third-party Google Photos MCP server into ./vendor.
# Safe to re-run: it updates and rebuilds an existing checkout.
set -euo pipefail

REPO_URL="https://github.com/savethepolarbears/google-photos-mcp.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SERVER_DIR="$REPO_ROOT/vendor/google-photos-mcp"

# Node 22.22+ is required by the server.
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
if [ "$NODE_MAJOR" -lt 22 ]; then
  echo "ERROR: Node.js 22.22+ is required (found $(node -v 2>/dev/null || echo none))." >&2
  echo "Install a newer Node (e.g. via nvm) and re-run." >&2
  exit 1
fi

mkdir -p "$REPO_ROOT/vendor"
if [ -d "$SERVER_DIR/.git" ]; then
  echo "==> Updating existing checkout in vendor/google-photos-mcp"
  git -C "$SERVER_DIR" pull --ff-only
else
  echo "==> Cloning $REPO_URL"
  git clone --depth 1 "$REPO_URL" "$SERVER_DIR"
fi

echo "==> Installing dependencies"
( cd "$SERVER_DIR" && npm install --no-audit --no-fund )

echo "==> Building"
( cd "$SERVER_DIR" && npm run build )

echo
echo "Done. Server built at: $SERVER_DIR/dist/index.js"
echo "Next: copy .env.example to .env, add your Google credentials, then run scripts/login.sh"
