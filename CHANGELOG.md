# Changelog

Both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` carry the version; change
them together. Each release is tagged `vX.Y.Z`.

## 2.3.0
- **Behaviour change:** only the `reporter` creates tickets. Every other role (the `reviewer`'s
  `ops` ticket, the `dispatcher`'s `factory` ticket, a `worker`'s follow-ups) sends the `reporter`
  a File request and carries on. New message format in `templates/messages.md`. No new labels or
  settings. See `docs/migration-2.3.0.md`.

## 2.2.1
- A `worker` acts on a `dispatcher` hand-off at once, without asking for confirmation, and stops
  only when the ticket cannot be done as sent. `agent-roles:setup` now recommends a permission
  mode or allowlist for `worker` sessions. No label or setting changes.

## 2.2.0
- New `agent-roles:setup` skill: detects a project's settings and confirms each with the owner,
  writes the project's wrapper skill (never overwriting an existing one), creates missing GitHub
  labels after confirmation, and validates the result with `skills/setup/scripts/validate.sh`.
  Other trackers get the wrapper and a label checklist.
- `scripts/check.sh` checks that the label list and wrapper template cover the core's labels and
  settings. Additive; no rule changes. See `docs/migration-2.2.0.md`.

## 2.1.0
- Resilience. Sessions holding `claimed` keep a `Heartbeat` comment; the `dispatcher` recovers stale
  claims (after 3 x `{HEARTBEAT_MINUTES}`, default 10) without discarding work, and escalates a
  second recovery to the owner. `P0`-`P3` priorities order the queue, optional `{WIP_LIMITS}` caps
  `in progress` and `in review`, the `dispatcher` posts a status report on the `factory` ticket, and
  a new `dispatcher` can take over from a dead one.
- Additive: new settings and labels are optional. A session that does not post heartbeats has its
  claims recovered after 3 x the interval. See `docs/migration-2.1.0.md`.

## 2.0.0
- **Breaking:** quality gate. New `reviewer` role (`agent-roles:reviewer`) and `in review` lifecycle
  stage between `in progress` and `verification`. A `worker` no longer merges its own PR: it opens
  it, moves the ticket to `in review` and hands off. The `reviewer` checks conformance, tests and
  CI, impact sections, and correctness and security, then merges or requests changes, and takes
  over the post-merge duties (`ops` ticket, `verification` or close, unblocking, `main` fast-forward).
  After 3 rounds of changes the ticket gets `needs-input` and goes to the owner.
- New optional `{REVIEW_COMMAND}` setting, review and message templates, `scripts/check.sh` checks.
- **Migrating:** run a `reviewer` session (without one, tickets stall at `in review`), create the
  `in review` and `needs-input` labels, set `{REVIEW_COMMAND}` if you want it, and remove any worker
  merge duties your wrapper skill restates. See `docs/migration-2.0.0.md`.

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
