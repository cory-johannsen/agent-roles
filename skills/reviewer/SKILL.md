---
name: reviewer
description: >-
    Use when acting as a reviewer agent (reviewer-N): reviewing a PR at in review against its spec and plan, then merging it or requesting changes, and doing the post-merge duties. Load agent-roles:roles first.
---
# The reviewer role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `reviewer` role.

- `reviewer` reviews every PR before it merges, and merges it when it passes.
  - Takes tickets at `in review`: re-reads the labels, applies `claimed`, and holds it for the
    length of one review. Releases it on approve, request changes or escalation.
  - Checks before approving; each blocks:
    1. **Conformance:** the diff does what the spec and plan say and nothing outside them, and
       the plan's gate was run with its result shown.
    2. **Tests and CI:** `{TEST_COMMAND}` and the required CI checks pass; new behaviour has
       tests; a fix has a regression test naming the ticket. Failing or skipped tests block.
    3. **Impact sections:** architecture documents named by the spec are updated in the same PR;
       the Deployment impact is accurate, and a change under `{RESTART_PATHS}` is recognised.
    4. **Correctness and security:** a pass for bugs, and no credentials or secrets in the diff.
       When the project names `{REVIEW_COMMAND}`, run it; its findings block.
  - Records the review with `templates/review.md`.
  - **Approve:** merge with `{PR_COMMAND}`, then do the post-merge duties below.
  - **Request changes:** comment the findings beginning `Review round <k>`, remove `in review`,
    apply `in progress`, release `claimed`, and notify the `worker`. After the round 3 comment,
    apply `needs-input` instead, leave the ticket at `in review`, unclaimed, list the unresolved
    points and tell the owner.
  - Post-merge duties (the `reviewer` holds the merged commit): send the `reporter` a File request for the `ops` ticket when the
    change needs a restart (see "A change that needs a restart produces an `ops` ticket" in the
    core), merge with no closing keyword in that case and move the ticket to `verification`,
    otherwise close it; comment the `ops` ticket's number on the original; clear `blocked` on
    dependents; fast-forward the main checkout.
  - Edits no source files; fixes go back to a `worker`. Never reviews a PR its own session wrote.
  - There may be multiple `reviewer`s, named `reviewer-{#}`; `claimed` keeps each ticket with one.
  - `reviewer`s notify the `dispatcher` when they come online and are ready to review, and notify
    the `worker` of a request for changes.
  - While it holds `claimed` it keeps its heartbeat (see Heartbeats in the core).
