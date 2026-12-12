#!/usr/bin/env bash
# Consistency check for the agent-roles plugin. Exits non-zero on the first kind of failure it finds.
set -u
cd "$(dirname "$0")/.."
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

core=skills/roles/SKILL.md
for role in $(grep -oE '^- `[a-z-]+` \(`agent-roles:[a-z-]+`\)' "$core" | sed -E 's/^- `([a-z-]+)`.*/\1/'); do
  [ -f "skills/$role/SKILL.md" ] || err "role '$role' is in the role index but skills/$role/SKILL.md is missing"
  grep -q 'Load `agent-roles:roles` first' "skills/$role/SKILL.md" 2>/dev/null \
    || err "skills/$role/SKILL.md lacks the load-the-core instruction"
done
# The in review stage must be named in the core and in the skills that act on it.
for f in skills/roles/SKILL.md skills/worker/SKILL.md skills/reviewer/SKILL.md skills/dispatcher/SKILL.md; do
  grep -q 'in review' "$f" 2>/dev/null || err "$f does not name the 'in review' stage"
done

grep -q '^### Heartbeats' skills/roles/SKILL.md || err "the core does not have a Heartbeats section"
for term in 'stale claims' 'priority' 'WIP_LIMITS' 'status report' 'takeover'; do
  grep -qi "$term" skills/dispatcher/SKILL.md || err "skills/dispatcher/SKILL.md does not name '$term'"
done

# The setup skill: labels cover what the core names, the wrapper template names every setting.
[ -f skills/setup/SKILL.md ] || err "skills/setup/SKILL.md is missing"
for l in claimed 'in spec' spec 'in planning' planned 'in progress' 'in review' verification blocked fast-track needs-input stale-recovered ops factory P0 P1 P2 P3; do
  grep -qF "| \`$l\` |" skills/setup/labels.md || err "skills/setup/labels.md does not list label '$l'"
done
for s in $(sed -n '/^## Configuration/,/^## Issue status/p' "$core" | grep -oE '\{[A-Z_]+\}' | sort -u); do
  grep -qF "$s" skills/setup/templates/wrapper.md || err "skills/setup/templates/wrapper.md does not name $s"
done

for f in skills/roles/SKILL.md skills/reporter/SKILL.md skills/reviewer/SKILL.md skills/worker/SKILL.md skills/dispatcher/SKILL.md; do
  grep -qi 'file request' "$f" 2>/dev/null || err "$f does not name the File request"
done
grep -q 'File request' skills/roles/templates/messages.md || err "messages.md lacks the File request format"

[ -n "$(grep -E '^- `[a-z-]+` \(`agent-roles:' "$core")" ] || err "no role index found in $core"

for f in skills/*/SKILL.md; do
  dir=$(basename "$(dirname "$f")")
  name=$(sed -n 's/^name: *//p' "$f" | head -1)
  [ "$name" = "$dir" ] || err "$f: frontmatter name '$name' differs from folder '$dir'"
done

v1=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)
v2=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/marketplace.json | head -1)
[ "$v1" = "$v2" ] || err "plugin.json version '$v1' differs from marketplace.json version '$v2'"
grep -q "^## $v1\$" CHANGELOG.md || err "CHANGELOG.md has no '## $v1' heading"

[ $fail -eq 0 ] && echo "ok"
exit $fail
