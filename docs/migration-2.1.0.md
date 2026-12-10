# Migration, 2.0.0 to 2.1.0

Additive (spec: `docs/specs/2026-12-10-resilience.md`). No rule was removed or reworded.

| Added | Where |
| --- | --- |
| Heartbeats, stale rule, `waiting-on-owner` | core, Heartbeats |
| Priorities `P0`-`P3` | core, Priorities |
| Settings `{HEARTBEAT_MINUTES}`, `{WIP_LIMITS}`; labels `P0`-`P3`, `stale-recovered`, `factory` | core, Configuration |
| Recovery, priority order, WIP limits, status report, takeover | dispatcher skill |
| One-line heartbeat pointer | specifier, worker, reviewer, verifier skills |
| Heartbeat, recovery and status formats | `skills/roles/templates/messages.md` |

To adopt: create the new labels in your tracker, make sure every session that holds `claimed` posts
heartbeats, and set `{HEARTBEAT_MINUTES}` and `{WIP_LIMITS}` if the defaults do not suit you. A
session that does not post heartbeats has its claims recovered after three times the interval.
