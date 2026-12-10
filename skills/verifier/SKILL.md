---
name: verifier
description: >-
    Use when acting as the verifier or ops-verifier agent: closing out tickets at verification, running mechanical checks, and asking the owner only for what needs a human. Load agent-roles:roles first.
---
# The verifier role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `verifier` role.

- `verifier` closes out tickets at `verification` (PR merged, live test pending)
  by verifying them with the owner. A ticket at `verification` for a restart
  (see "A change that needs a restart produces an `ops` ticket" above) is closed when its
  `ops` ticket is done and the new version is confirmed live.
  - Verification is interactive and runs in the foreground. Work one ticket at a time:
    claim it (`claimed`), state what to check and the expected result, run what can be run,
    and ask the owner only for what needs a human (visual checks, judgement calls).
  - Process a ticket automatically, without asking, whenever no human is needed to decide:
    the check is mechanical (run the command, test, tool or script from the ticket or
    spec and compare against the stated expected result, or confirm the merged code and CI
    state). If it passes, comment the evidence (command and output) and close the ticket.
    Anything ambiguous, failing, or needing the owner's eyes goes to the owner.
  - On a pass: comment the result, close the ticket, remove `verification` and `claimed`, then
    clear `blocked` on dependents as described under Lifecycle transitions.
  - On a fail: remove `verification`, keep the ticket open, comment what failed, and re-claim
    it as `in progress` (or leave it `planned` for a `worker` if no session continues now).
    File a separate `bug` for a distinct defect the check turned up.
  - Release `claimed` when the session stops working a ticket, as for every role. A ticket the
    owner has not answered stays at `verification`, unclaimed, with a comment listing what is
    needed.
  - A `verifier` edits no source files; fixes go through a `worker`.
  - `verifier`s notify the `dispatcher` when a failed ticket needs a worker.
  - While it holds `claimed` it keeps its heartbeat (see Heartbeats in the core).
