#!/usr/bin/env bash
# Validate a project's agent-roles setup.
# Usage: validate.sh <wrapper SKILL.md> [--existing-labels FILE | --no-tracker]
#   --existing-labels FILE  read existing label names (one per line) from FILE instead of GitHub
#   --no-tracker            skip the GitHub checks (other trackers)
# Prints PASS or FAIL per item; exits non-zero if any item fails.
set -u
wrapper=${1:-}; shift || true
mode=gh; labels_file=
while [ $# -gt 0 ]; do
  case $1 in
    --existing-labels) mode=file; labels_file=${2:-}; shift 2 ;;
    --no-tracker) mode=none; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done
[ -n "$wrapper" ] || { echo "usage: validate.sh <wrapper SKILL.md> [--existing-labels FILE | --no-tracker]" >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
fail=0
pass() { echo "PASS: $*"; }
bad() { echo "FAIL: $*"; fail=1; }

if [ -f "$wrapper" ]; then pass "wrapper exists: $wrapper"; else bad "wrapper not found: $wrapper"; fi
if [ -f "$wrapper" ]; then
  grep -q 'agent-roles:roles' "$wrapper" && pass "wrapper loads agent-roles:roles" || bad "wrapper does not load agent-roles:roles"
  for s in TRACKER NOTIFY_CHANNEL RESTART_PATHS TEST_COMMAND PR_COMMAND; do
    grep -q "{$s}" "$wrapper" && pass "setting {$s} named" || bad "setting {$s} missing from the wrapper"
  done
  grep -qE '<project>|<Rules specific|<tracker, and|<command|<number,|<paths whose|<default names|<how roles|<limits for|<commands to open|<for example' "$wrapper" && bad "wrapper still has template placeholders" || pass "no template placeholders left"
fi

wanted=$(sed -n 's/^| `\([^`]*\)` | `[0-9a-f]\{6\}` |.*/\1/p' "$here/labels.md")
case $mode in
  none) echo "SKIP: tracker checks (--no-tracker)" ;;
  file)
    [ -f "$labels_file" ] || { bad "labels file not found: $labels_file"; exit 1; }
    have=$(cat "$labels_file") ;;
  gh)
    if gh auth status >/dev/null 2>&1; then pass "gh is authenticated"; else bad "gh is not authenticated"; fi
    if gh repo view >/dev/null 2>&1; then pass "gh can reach the repository"; else bad "gh cannot reach the repository"; fi
    have=$(gh label list --limit 200 --json name -q '.[].name' 2>/dev/null) ;;
esac
if [ "$mode" != none ]; then
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    printf '%s\n' "$have" | grep -qxF "$l" && pass "label '$l' exists" || bad "label '$l' is missing"
  done <<< "$wanted"
fi
exit $fail
