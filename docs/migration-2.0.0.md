# Migration table, 1.2.0 to 2.0.0

Behaviour changes (spec: `docs/specs/2026-12-10-reviewer-role.md`). Each moved rule appears once.

| Rule at 1.2.0 | Now |
| --- | --- |
| Worker holds `claimed` and `in progress` until its PR merges | Worker applies `in review`, removes `in progress` and `claimed` when it opens the PR (core, Lifecycle transitions; worker skill) |
| Worker merges its PR | `reviewer` merges (reviewer skill) |
| Worker files the `ops` ticket and moves the original to `verification` after merge | `reviewer` does, as the holder of the merged commit (core restart section; reviewer skill) |
| The agent that merged a PR clears `blocked` on dependents | Unchanged text, the merger is now the `reviewer` |
| Lifecycle `in progress` → `verification` | `in progress` → `in review` → `verification` |
| (none) | `reviewer` skill, `in review` and `needs-input` labels, `{REVIEW_COMMAND}`, 3-round escalation |

Unchanged: specifier, planner, reporter and verifier rules; the dispatcher gains one line (never
offer an `in review` ticket to a worker; notify reviewers on startup).

Wrapper skills: remove any restated worker merge, post-merge ops-ticket or "hold `claimed` until
merge" rules, and add the `in review` and `needs-input` labels to your tracker.
