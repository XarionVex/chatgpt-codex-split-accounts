#!/usr/bin/env bash
# Manage per-account Codex CLI profiles via CODEX_HOME.
#
# The Codex CLI stores its login under $CODEX_HOME (default ~/.codex).
# Pointing CODEX_HOME at a profile folder gives that Codex instance its own
# independent login, without touching the unified ChatGPT/Codex desktop app
# or the default ~/.codex profile.
#
# Profiles live under $CODEX_PROFILES_ROOT (default ~/.codex-profiles).
#
# This script never reads, prints, copies, or backs up auth tokens. `list`
# only reports whether an auth.json file exists in each profile folder.
#
# Usage:
#   ./scripts/codex-profile.sh add primary
#   ./scripts/codex-profile.sh login primary
#   ./scripts/codex-profile.sh run secondary exec "fix the tests"
#   ./scripts/codex-profile.sh list
set -euo pipefail

ROOT="${CODEX_PROFILES_ROOT:-$HOME/.codex-profiles}"
COMMAND="${1:-}"
NAME="${2:-}"
if [ $# -ge 3 ]; then
  shift 2
  CODEX_ARGS=("$@")
else
  CODEX_ARGS=()
  [ $# -ge 2 ] && shift 2 || shift $# || true
fi

die() { echo "error: $*" >&2; exit 1; }

# validate_name runs in the main shell (NOT a $() subshell) so die exits
# the script instead of just the subshell.
validate_name() {
  local n="$1"
  [ -n "$n" ] || die "A profile name is required (letters, digits, dash, underscore)."
  case "$n" in
    *[!A-Za-z0-9_-]*|'') die "Invalid profile name '$n'. Use letters, digits, dash, underscore." ;;
    [!A-Za-z0-9]*) die "Invalid profile name '$n'. Use letters, digits, dash, underscore." ;;
  esac
}

profile_path() {
  validate_name "$1"
  printf '%s/%s' "$ROOT" "$1"
}

assert_codex() {
  command -v codex >/dev/null 2>&1 || die "The 'codex' CLI was not found on PATH. Install it first (e.g. npm i -g @openai/codex) and retry."
}

with_profile() {
  local path="$1"; shift
  assert_codex
  CODEX_HOME="$path" codex "$@"
}

case "$COMMAND" in
  add)
    path="$(profile_path "$NAME")"
    if [ -d "$path" ]; then
      echo "Profile '$NAME' already exists: $path"
    else
      mkdir -p "$path"
      echo "Created profile '$NAME': $path"
    fi
    echo "Next: ./scripts/codex-profile.sh login $NAME   (sign in as that account)"
    ;;

  list)
    if [ ! -d "$ROOT" ]; then
      echo "No profiles yet. '$ROOT' does not exist."
      echo "Create one: ./scripts/codex-profile.sh add primary"
      exit 0
    fi
    found=0
    for d in "$ROOT"/*/; do
      [ -d "$d" ] || continue
      found=1
      name="$(basename "$d")"
      if [ -f "$d/auth.json" ]; then state="logged in (auth file present)"; else state="not logged in"; fi
      printf '%-20s %s\n' "$name" "$state"
    done
    [ "$found" = 1 ] || echo "No profiles found under $ROOT."
    ;;

  login)
    path="$(profile_path "$NAME")"
    [ -d "$path" ] || die "Profile '$NAME' does not exist. Create it first: ./scripts/codex-profile.sh add $NAME"
    echo "Starting 'codex login' for profile '$NAME' ($path)."
    echo "Complete the sign-in in your browser as the account meant for this profile."
    with_profile "$path" login
    ;;

  run)
    path="$(profile_path "$NAME")"
    [ -d "$path" ] || die "Profile '$NAME' does not exist. Create it first: ./scripts/codex-profile.sh add $NAME"
    [ -f "$path/auth.json" ] || die "Profile '$NAME' has no login yet. Run: ./scripts/codex-profile.sh login $NAME"
    with_profile "$path" "${CODEX_ARGS[@]}"
    ;;

  *)
    echo "Usage: $0 <add|list|login|run> [profile] [codex args...]" >&2
    exit 2
    ;;
esac
