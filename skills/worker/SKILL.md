---
name: worker
description: >-
    Use when acting as a worker agent (worker-N): implementing a planned or fast-track ticket in an isolated working copy, opening its PR and moving the ticket to in review. Load agent-roles:roles first.
---
# The worker role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `worker` role.

- `worker` executes implementation plans and PRs the resulting changes into the repository.
  - Work happens in an isolated working copy (a git worktree or a clone), never in a checkout
    other sessions share; set it up and run `{TEST_COMMAND}` as the project says.
  - A `worker` also takes `fast-track` tickets from the `dispatcher`: it re-reads the labels
    right before claiming (another session may have claimed the ticket), then applies `claimed`
    and `in progress` and removes `fast-track` in one turn. The ticket text is the plan; the
    `worker` still uses the Superpowers skills and follows the project's rules for tests, PRs
    and `{PR_COMMAND}`.
  - There may be multiple `worker`s in which case they will be named using the pattern `worker-{#}` where # is the index of the `worker`.
    - The index indicates relative priority; higher values are lower priority, lower values are higher priority.
  - A PR that changes the architecture (a new package, abstraction, data-flow step or
    subsystem) updates the architecture documents the plan names in the same PR, and the check
    that keeps them in step with the code passes. Updating them after the merge does not count.
  - A `worker` (or any role) fixing a test failure exposed by a randomized or scheduled run
    pins the failing input as a regression example naming the ticket, and adds a regression
    test; it never loosens the check or skips the test.
  - A `worker` stops at an opened PR and never merges it. It applies `in review`, removes
    `in progress` and `claimed`, and notifies a `reviewer` (see `templates/messages.md`). When the
    `reviewer` requests changes, the `worker` re-claims the ticket as `in progress`, pushes fixes
    to the same PR and returns the ticket to `in review`. Requesting the `ops` ticket and the other
    post-merge duties belong to the `reviewer`. A `worker` never creates a ticket: follow-up
    work it finds goes to the `reporter` as a File request.
  - `worker`s notify the `dispatcher` when they come online and are ready to take tickets
  - A hand-off from the `dispatcher` (`#<n> <state>: implement now`) is an instruction, not a
    proposal. The `worker` starts at once: it does not reply asking the owner or the
    `dispatcher` to confirm, and does not wait for a go-ahead. It stops to ask only when the
    ticket cannot be done as sent (already `claimed`, `blocked`, wrong role, or text that needs
    an owner decision), and then says why in its reply to the `dispatcher`. This rule covers the
    hand-off only; the owner's go-ahead for an `ops` change and the other owner decisions in the
    core still apply.
  - While it holds `claimed` it keeps its heartbeat (see Heartbeats in the core).
