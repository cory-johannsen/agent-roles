# Quality gates: a `reviewer` role and an `in review` stage

Status: approved by the owner. Target release: 2.0.0 (breaking).

## Problem

A `worker` writes a change and merges its own PR. Nothing independent checks the change against
its spec and plan, the tests, the impact sections, or its correctness before it lands.

## Goals

1. An independent session reviews every PR before it merges.
2. The ticket's tracked state shows that a review is under way or waiting.
3. A review that keeps failing reaches the owner instead of looping.

## Non-goals

Resilience (stale claims, WIP limits), bootstrap tooling, and any change to specification,
planning, dispatch or verification beyond what the gate needs.

## Design

### Lifecycle

The sequence becomes `in spec` → `spec` → `in planning` → `planned` → `in progress` →
`in review` → `verification` (when a live test is still needed) → closed. `in review` replaces
`in progress`; a ticket carries one lifecycle label at a time, plus `claimed`.

- Every ticket that produces a PR passes through `in review`, `fast-track` tickets included.
  `ops` tickets have no PR and never enter it.
- A `worker` that opens its PR applies `in review`, removes `in progress` and `claimed`, and
  notifies the `reviewer` (`#<n> in review: PR <link>`). Opening a PR no longer keeps `claimed`.
- The `reviewer` claims the ticket (re-reading the labels first) and holds `claimed` for the
  length of one review, releasing it on approve, request changes or escalation.
- **Request changes:** the `reviewer` comments the findings, removes `in review`, applies
  `in progress`, releases `claimed`, and notifies the `worker`. The worker re-claims the ticket
  as `in progress` and pushes fixes to the same PR, then returns it to `in review`.
- **Approve:** the `reviewer` merges with `{PR_COMMAND}` and performs the post-merge duties below.
- **Round count:** each request-changes comment begins `Review round <k>`. After the comment for
  round 3 the ticket is not sent back: the `reviewer` applies `needs-input`, leaves the ticket at
  `in review`, unclaimed, with a comment listing the unresolved points, and tells the owner.

### The `reviewer` role (new skill `agent-roles:reviewer`)

Checks before approving, all of which block:
1. **Conformance:** the diff does what the spec and plan say and nothing outside them, and the
   plan's gate was run with its result shown.
2. **Tests and CI:** `{TEST_COMMAND}` and the required CI checks pass; new behaviour has tests; a
   fix has a regression test naming the ticket. Failing or skipped tests block.
3. **Impact sections:** architecture documents named by the spec are updated in the same PR; the
   Deployment impact is accurate, and a change under `{RESTART_PATHS}` is recognised.
4. **Correctness and security:** a pass for bugs, and no credentials or secrets in the diff. A
   project may name `{REVIEW_COMMAND}` (optional); when set, the reviewer runs it and its
   findings block.

Post-merge duties move from the `worker` to the `reviewer`, because it holds the merged commit:
file the `ops` ticket when the change needs a restart, merge with no closing keyword in that case
and move the ticket to `verification`, otherwise close it; comment the ops ticket number on the
original; clear `blocked` on dependents; fast-forward the main checkout.

Limits: the `reviewer` edits no source files (fixes go back to a `worker`) and never reviews a PR
that its own session wrote. There may be several, named `reviewer-{#}`, and each ticket is
reviewed by one at a time via `claimed`.

### Changes to other roles

- `worker`: stops at an opened PR; no merging, no post-merge duties; applies `in review`; handles
  request-changes as above. Its skill loses the post-merge ops-ticket paragraph.
- `dispatcher`: a ticket at `in review` is not offered to a `worker`; the `dispatcher` notifies
  `reviewer`s when it comes online, and `reviewer`s notify it when they come online.
- `verifier`: unchanged.
- Core: lifecycle sequence, `in review` transitions, the "restart produces an `ops` ticket"
  section (the filer is now the `reviewer`), role index, presence recipients and `{REVIEW_COMMAND}`
  in Configuration.
- Message formats gain `in review` and request-changes lines.

### Templates and check

- `skills/reviewer/templates/review.md`: review comment with round number, the four checks, each
  pass or fail with evidence, and the decision.
- `scripts/check.sh` also requires: `reviewer` in the role index and a skill; `in review` named
  in the core lifecycle and in the worker, reviewer and dispatcher skills.

## Architecture impact

README skill table and lifecycle description updated. No other architecture documents.

## Deployment impact

None; users take the change by updating the plugin.

## Compatibility and versioning

Breaking: a `worker` no longer merges, and projects need a `reviewer` session or tickets stall at
`in review`. Release 2.0.0, tagged `v2.0.0`, with a CHANGELOG migration note: add a `reviewer`
session, create the `in review` and `needs-input` labels, set `{REVIEW_COMMAND}` if wanted.
Wrappers that restate worker merge duties must drop them.

## Acceptance

- `scripts/check.sh` passes, including the new checks.
- Each moved rule appears once, with a migration table in `docs/migration-2.0.0.md`.
- The lifecycle in the core, README and every role skill agrees on `in review`.
- CHANGELOG has the 2.0.0 entry and migration note.

## Open questions

None.

## Owner approval

Approved by the owner on 2026-12-10.
