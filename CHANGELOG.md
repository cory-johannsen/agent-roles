# Changelog

Both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` carry the version; change
them together. Each release is tagged `vX.Y.Z`.

## 1.2.0
- Split the role rules into one skill per role (`agent-roles:reporter`, `specifier`, `planner`,
  `dispatcher`, `worker`, `verifier`). `agent-roles:roles` stays as the shared core with a role
  index. **A harness that loads only `agent-roles:roles` no longer sees the role rules; load the
  role skill too.** Rule text is unchanged (see `docs/migration-1.2.0.md`).
- Templates for specs, plans, ops tickets, verification records and messages.
- `scripts/check.sh` consistency check.

## 1.1.0
- Presence announcements: an agent assigned a role notifies the other agents that it is online,
  and notifies them when it is told to shut down.

## 1.0.0
- Packaged as an installable plugin: plugin and marketplace manifests, skill at `skills/roles/SKILL.md`.
- Roles, ticket lifecycle, `claimed` rules, `blocked`/`fast-track`/`ops` tickets.
