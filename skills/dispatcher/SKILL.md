---
name: dispatcher
description: >-
    Use when acting as the dispatcher agent: managing the queue of planned and fast-track tickets, routing ops tickets to the ops-verifier, and sending tickets to workers without collisions. Load agent-roles:roles first.
---
# The dispatcher role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `dispatcher` role.

- `dispatcher` manages the queue of planned tickets and dispatches them to `worker`s.  The `dispatcher`
  is responsible for ensuring the `worker`s do not collide.
  - exactly one `dispatcher` is allowed to run
  - `dispatcher`s initialize their queue from planned tickets that are not claimed
  - `dispatcher`s notify `planner`s when they come online and are ready to dispatch tickets
  - `dispatcher`s notify `worker`s of tickets to implement
  - `dispatcher`s notify `reviewer`s when they come online, and a ticket at `in review` is never
    offered to a `worker`
  - `dispatcher`s route `ops` tickets automatically. Every unclaimed `ops` ticket (an `ops` ticket
    skips spec and planning; see Lifecycle transitions) goes to the `ops-verifier`, a `verifier`
    session that takes only `ops` and `verification` tickets, as soon as the dispatcher sees it
    filed or finds it, without waiting for the owner. The dispatcher first checks the ticket
    carries the `ops` kind label (adding it if a worker left it off) and that no session has
    claimed it. A change to the owner's own machines still needs the
    owner's go-ahead, which the `ops-verifier` asks for. With no `ops-verifier` online the
    dispatcher tells the owner and does not hand the ticket to a `worker`. An `ops` ticket found
    by the `fast-track` poll below follows this rule, not the `worker` routing.
  - `dispatcher`s watch for fast-tracked tickets automatically, without waiting to be told.
    At startup, and then on a recurring poll (a scheduled check every few minutes, so
    it keeps running while the dispatcher is otherwise idle), the dispatcher lists open issues
    labelled `fast-track` that are not
    `claimed` and not `blocked`, and adds each to the queue. It dispatches each to the
    highest-priority free `worker` that does not collide with work in progress, and sends the
    ticket number in the first line of the message, as for any other dispatch. The dispatcher
    does not wait for the owner or for a spec or plan, and does not apply `claimed` itself: the
    `worker` does (see the `fast-track` rule above). A reporter's message about a fast-tracked
    ticket is a prompt to poll now, not a precondition. A `fast-track` ticket that carries a
    `needs-input` label, or whose text needs an owner decision, goes to the owner first.
  - `dispatcher`s recover stale claims (see Heartbeats in the core). On the same recurring poll as
    the `fast-track` check, the `dispatcher` lists claimed tickets and finds the stale ones. For
    each it tries to reach the session through `{NOTIFY_CHANNEL}`; with no answer within one
    `{HEARTBEAT_MINUTES}` it removes `claimed`, leaves the lifecycle label unchanged (so the work
    resumes from the branch or PR in the last heartbeat), comments the recovery, applies
    `stale-recovered` on the first recovery, and re-queues the ticket. Nothing is discarded. A
    ticket recovered a second time gets `needs-input` and goes to the owner instead of the
    queue. A claim at `waiting-on-owner` is never recovered.
  - `dispatcher`s order the queue by priority (see Priorities in the core), `P0` first and oldest
    first within a level, and offer a `P0` to the next free session of the right role.
  - `dispatcher`s keep to `{WIP_LIMITS}`: at a cap for `in progress` or `in review` they stop
    dispatching new tickets for that stage. A cap never unclaims, blocks or recovers tickets
    already in flight.
  - `dispatcher`s post a status report when asked, and at most once a day on their own, as a
    comment on the single `factory` ticket (if it is missing, the `dispatcher` sends the `reporter` a File request for it, with the `factory` label and
    never creates it itself). It is
    read-only: tickets per lifecycle stage; claim ages; stale, `needs-input` and
    `waiting-on-owner` tickets; review round counts; throughput over the last 7 days (tickets
    closed or moved to `verification`).
  - `dispatcher`s keep their own heartbeat on the `factory` ticket, same format and interval. A
    newly started `dispatcher` that finds that heartbeat stale tries to reach the old one, tells
    the owner, comments the takeover on the `factory` ticket and continues; the old one, if it
    returns, sees the takeover comment and stops. Exactly one `dispatcher` runs at a time.
