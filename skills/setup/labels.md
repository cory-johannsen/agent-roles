# Labels

The single list of labels the factory uses. A project may rename them (see the core's
Configuration); `validate.sh` checks these names. Create only the ones that are missing; never
edit or delete an existing label.

| Label | Colour | Description |
| --- | --- | --- |
| `claimed` | `d93f0b` | A session is actively working this ticket right now |
| `in spec` | `c5def5` | A specification is being written |
| `spec` | `bfd4f2` | Specified; ready for planning |
| `in planning` | `c5def5` | An implementation plan is being written |
| `planned` | `bfd4f2` | Planned; ready for a worker |
| `in progress` | `fbca04` | A worker is implementing it |
| `in review` | `d4c5f9` | PR open; waiting for or under review |
| `verification` | `0e8a16` | Merged; waiting for a live test or its ops ticket |
| `blocked` | `b60205` | Depends on a ticket that is not resolved |
| `fast-track` | `1d76db` | Skips spec and planning; ready for dispatch |
| `needs-input` | `e99695` | Needs a decision from the owner |
| `stale-recovered` | `f9d0c4` | A stale claim was recovered once |
| `ops` | `5319e7` | Operational work with no code change to PR |
| `factory` | `ededed` | The factory status ticket |
| `P0` | `b60205` | Highest priority |
| `P1` | `d93f0b` | High priority |
| `P2` | `fbca04` | Normal priority (the default) |
| `P3` | `c2e0c6` | Low priority |
