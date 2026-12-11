#!/usr/bin/env bash
# Sync the shared memory vault between the repo copy and the local canonical copy.
#
# Canonical local vault : ~/.codex-profiles/shared/memory.md
#                         (override with $CODEX_SHARED_MEMORY, or
#                          $CODEX_PROFILES_ROOT/shared/memory.md)
# Repo copy             : <repo>/shared-memory/MEMORY.md
#
# ChatGPT/Codex server memory is per-account and cannot be merged. This vault
# is the local bridge: Codex profiles read it via AGENTS.md, and you carry
# facts between the two accounts by running this script after edits.
#
# Never put tokens, passwords, or auth.json contents in the vault.
#
# Usage:
#   ./scripts/sync-memory.sh                 # repo -> local (default)
#   ./scripts/sync-memory.sh local-to-repo   # local -> repo
#   ./scripts/sync-memory.sh auto            # whichever is newer
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_FILE="$REPO_ROOT/shared-memory/MEMORY.md"
LOCAL_FILE="${CODEX_SHARED_MEMORY:-${CODEX_PROFILES_ROOT:-$HOME/.codex-profiles}/shared/memory.md}"
DIRECTION="${1:-repo-to-local}"

[ -f "$REPO_FILE" ] || { echo "error: Missing vault file: $REPO_FILE" >&2; exit 1; }
mkdir -p "$(dirname "$LOCAL_FILE")"

copy_vault() { cp "$1" "$2"; echo "Synced: $1 -> $2"; }

case "$DIRECTION" in
  repo-to-local)
    copy_vault "$REPO_FILE" "$LOCAL_FILE"
    ;;
  local-to-repo)
    if [ -f "$LOCAL_FILE" ]; then
      copy_vault "$LOCAL_FILE" "$REPO_FILE"
    else
      copy_vault "$REPO_FILE" "$LOCAL_FILE"
      echo "No local vault yet — seeded it from the repo copy."
    fi
    ;;
  auto)
    if [ ! -f "$LOCAL_FILE" ]; then
      copy_vault "$REPO_FILE" "$LOCAL_FILE"
    elif [ "$LOCAL_FILE" -nt "$REPO_FILE" ]; then
      copy_vault "$LOCAL_FILE" "$REPO_FILE"
    else
      copy_vault "$REPO_FILE" "$LOCAL_FILE"
    fi
    ;;
  *)
    echo "Usage: $0 [repo-to-local|local-to-repo|auto]" >&2
    exit 2
    ;;
esac

echo "Canonical vault: $LOCAL_FILE"
echo "Tip: after Codex adds facts locally, run: ./scripts/sync-memory.sh local-to-repo  then commit the repo copy."
