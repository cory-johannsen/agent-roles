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
