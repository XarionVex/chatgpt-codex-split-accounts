#!/usr/bin/env bash
# Install the codex-account-profiles skill into ~/.claude/skills.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE="$REPO_ROOT/skills/codex-account-profiles"
DEST="$HOME/.claude/skills/codex-account-profiles"

[ -f "$SOURCE/SKILL.md" ] || { echo "error: Skill source not found: $SOURCE/SKILL.md" >&2; exit 1; }

mkdir -p "$DEST"
cp -R "$SOURCE"/. "$DEST"/
echo "Installed skill to: $DEST"
echo "Restart Claude Code (or start a new session) so the skill is picked up."
