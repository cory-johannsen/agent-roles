# Migration table, 1.1.0 to 1.2.0

Every rule moved without rewording. Line numbers are those of `skills/roles/SKILL.md` at 1.1.0.

| 1.1.0 lines | Content | 1.2.0 location |
| --- | --- | --- |
| 1-216 | Configuration, Issue status, claiming, lifecycle, restart/`ops`, Superpowers, main fast-forward, presence | `skills/roles/SKILL.md`, unchanged |
| 217-226 | `reporter` | `skills/reporter/SKILL.md` |
| 227-250 | `specifier` | `skills/specifier/SKILL.md` |
| 251-256 | `planner` | `skills/planner/SKILL.md` |
| 257-282 | `dispatcher` | `skills/dispatcher/SKILL.md` |
| 283-303 | `worker` | `skills/worker/SKILL.md` |
| 305-326 | `verifier` and `ops-verifier` | `skills/verifier/SKILL.md` |
| 328 | architecture-documentation duty note | `skills/roles/SKILL.md`, end of file |

Added: the core's Role index, the load-the-core line at the top of each role skill, the templates,
and `scripts/check.sh`.

To reproduce the check, extract the 1.1.0 file with `git show v1.1.0:skills/roles/SKILL.md` (or the
commit before this PR) and diff each range against its role skill body.
