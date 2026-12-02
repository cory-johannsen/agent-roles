# Changelog

Both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` carry the version; change
them together. Each release is tagged `vX.Y.Z`.

## 1.1.0
- Presence announcements: an agent assigned a role notifies the other agents that it is online,
  and notifies them when it is told to shut down.

## 1.0.0
- Packaged as an installable plugin: plugin and marketplace manifests, skill at `skills/roles/SKILL.md`.
- Roles, ticket lifecycle, `claimed` rules, `blocked`/`fast-track`/`ops` tickets.
