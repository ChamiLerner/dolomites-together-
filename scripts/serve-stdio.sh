#!/usr/bin/env bash
# STDIO launcher used by .mcp.json. Do not print to stdout — the MCP client
# communicates over stdout via JSON-RPC. Diagnostics go to stderr only.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SERVER="$REPO_ROOT/vendor/google-photos-mcp/dist/index.js"

if [ ! -f "$SERVER" ]; then
  echo "google-photos MCP: server not built. Run scripts/setup.sh first." >&2
  exit 1
fi

# Run from repo root so the server's dotenv picks up ./.env
cd "$REPO_ROOT"
exec node "$SERVER" --stdio
