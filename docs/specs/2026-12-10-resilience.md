# Resilience: heartbeats, stale-claim recovery, priorities, WIP limits, status report

Status: approved by the owner. Target release: 2.1.0.

## Problem

A session that dies holding `claimed` leaves its ticket stuck: nothing detects it and nothing
recovers it. The dispatcher's queue order among planned tickets is undefined, nothing caps work
in flight, nobody can see the factory's state at a glance, and if the single dispatcher dies,
dispatch and recovery stop.

## Goals

1. Detect dead sessions from the tracker alone and recover their tickets without losing work.
2. Order the queue by priority and cap work in flight.
3. Give the owner a status view of the factory.
4. Let a new dispatcher take over from a dead one.

## Non-goals

Bootstrap tooling; changes to the roles' non-resilience rules; anything needing a service beyond
the tracker and `{NOTIFY_CHANNEL}`.

## Design

### Heartbeats

- A session holding `claimed` keeps exactly one comment on the ticket headed `Heartbeat`, and
  edits it in place (creating it on claim). It carries role, session name, UTC time, state, and
  the branch or PR when there is one (format in `skills/roles/templates/messages.md`).
- Refresh at least every `{HEARTBEAT_MINUTES}` (default 10). A claim is **stale** when its
  heartbeat is older than 3 × `{HEARTBEAT_MINUTES}`, or absent that long after `claimed` was
  applied.
- State `waiting-on-owner` marks a claim as not stale (the specifier waiting at `in spec`, a
  `verifier` waiting for a human). Such claims are never recovered, and are listed with their age
  in the status report.
- When the session releases `claimed` it sets the heartbeat state to `released`.

### Recovery (dispatcher)

- On the same recurring poll as the `fast-track` check, the `dispatcher` lists claimed tickets and
  finds the stale ones.
- For each: try to reach the session through `{NOTIFY_CHANNEL}`. No answer within one interval:
  remove `claimed`, leave the lifecycle label unchanged (so the work resumes from the branch or
  PR in the last heartbeat), comment the recovery, apply `stale-recovered` on the first recovery,
  and re-queue the ticket. Nothing is discarded.
- The next session to claim the ticket reads the last heartbeat and resumes from it.
- A ticket recovered a second time gets `needs-input` and goes to the owner instead of the queue.

### Priorities

- Labels `P0`–`P3`. A ticket with none counts as `P2`. The queue orders by priority, then oldest
  first. A `P0` may jump the queue and is offered to the next free session of the right role.
- Priority never overrides `blocked`, `claimed` or the WIP limits' existing in-flight work.

### WIP limits

- `{WIP_LIMITS}` (optional): maximum tickets at `in progress` and at `in review` at once. Unset
  means no cap. At a cap the `dispatcher` stops dispatching new tickets for that stage. It never
  unclaims, blocks or recovers tickets already in flight because of a cap.

### Status report

- The `dispatcher` posts it when asked and at most once a day on its own, as a comment on the
  single `factory` ticket (created if missing, label `factory`). Read-only. Contents: tickets per
  lifecycle stage; claim ages; stale, `needs-input` and `waiting-on-owner` tickets; review round
  counts; throughput over the last 7 days (tickets closed or moved to `verification`).

### Dispatcher takeover

- The `dispatcher` keeps its own heartbeat comment on the `factory` ticket, same format and
  interval. A newly started `dispatcher` that finds that heartbeat stale tries to reach the old
  one, tells the owner, then comments the takeover and continues; the old one, if it returns,
  sees the takeover comment and stops. Exactly one `dispatcher` runs at a time.

### Placement

- Core: Configuration (`{HEARTBEAT_MINUTES}`, `{WIP_LIMITS}`, labels `P0`–`P3`,
  `stale-recovered`, `factory`), a Heartbeats section for every role holding `claimed`, the
  priority rule, role index and presence note.
- `dispatcher` skill: recovery, priority ordering, WIP limits, status report, takeover.
- Role skills for `specifier`, `worker`, `reviewer` and `verifier`: one line each pointing to the
  Heartbeats section.
- `skills/roles/templates/messages.md`: the heartbeat, recovery and status-report formats.
- `scripts/check.sh`: the core names heartbeats; the dispatcher skill names recovery, priorities,
  WIP limits, status report and takeover.

## Architecture impact

README configuration table and lifecycle description updated. No other architecture documents.

## Deployment impact

None; users take the change by updating the plugin.

## Compatibility and versioning

Additive. New settings and labels are optional with defaults; existing wrappers keep working.
The one new obligation is that sessions holding `claimed` post heartbeats, and a session that
does not will see its claims recovered after 3 × `{HEARTBEAT_MINUTES}`. Release 2.1.0, tagged
`v2.1.0`, with a CHANGELOG note and `docs/migration-2.1.0.md`.

## Acceptance

- `scripts/check.sh` passes, including the new checks.
- Every moved or added rule appears once; core, README and role skills agree on the settings.
- CHANGELOG has the 2.1.0 entry and note.

## Open questions

None.

## Owner approval

Approved by the owner on 2026-12-10.
