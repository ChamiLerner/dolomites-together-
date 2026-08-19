#!/usr/bin/env bash
# One-time Google Photos login (HTTP mode).
# Starts the server locally; open the printed URL in your browser to authorize.
# Tokens are saved to vendor/google-photos-mcp/tokens.db and reused by the MCP.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SERVER="$REPO_ROOT/vendor/google-photos-mcp/dist/index.js"

if [ ! -f "$SERVER" ]; then
  echo "ERROR: server not built. Run scripts/setup.sh first." >&2
  exit 1
fi
if [ ! -f "$REPO_ROOT/.env" ]; then
  echo "ERROR: .env not found. Copy .env.example to .env and add your Google credentials." >&2
  exit 1
fi

# Run from repo root so the server's dotenv picks up ./.env
cd "$REPO_ROOT"
PORT="${PORT:-3000}"
echo "Starting login server. When it's up, open this in your browser:"
echo "    http://localhost:${PORT}/auth"
echo "After you see the success page, stop this process with Ctrl-C."
echo
exec node "$SERVER"
