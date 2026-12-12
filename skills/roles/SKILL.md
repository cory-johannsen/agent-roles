---
name: roles
description: >-
    Use when acting as, or coordinating with, a reporter, specifier, planner,
    dispatcher, worker, reviewer, or verifier agent on a project's ticket pipeline, or when
    deciding whether to apply or release the `claimed` label or a lifecycle
    label (`in spec`, `spec`, `in planning`, `planned`, `in progress`, `in review`) on a
    ticket. Covers who may run specification interactively, when to
    hand off between roles, announcing that a role is online or shutting down, heartbeats on claimed tickets and recovery of stale claims, and how `claimed`/lifecycle labels and the ticket
    assignee must track active work. Shared core: each role's own rules are in its role skill.
---
# Agent Roles & Issue Lifecycle

A set of named agent roles and a ticket lifecycle for projects where several AI agent sessions
work one tracker at the same time. The roles keep sessions from colliding and keep each ticket's
tracked state equal to the real state of the work. Everything project-specific (the tracker, the
label names, how roles reach one another, which changes need a restart, the test and PR
commands) is named in **Configuration** below; a project supplies those and layers its own
rules on top of this skill.

## Configuration

A project that uses this skill supplies each of these, usually in its own wrapper skill or in its
agent instructions file. The rest of this skill refers to them by the names in braces.

- `{TRACKER}`: the issue tracker and how an agent reads and writes tickets, labels, comments and
  pull requests (its API or CLI, and where the credentials live; the credentials never go in a
  skill or a ticket).
- Label names: `{LABEL_CLAIMED}` (this skill says `claimed`), the lifecycle labels (`in spec`,
  `spec`, `in planning`, `planned`, `in progress`, `in review`, `verification`), and the flag
  labels (`blocked`, `fast-track`, `needs-input`, `stale-recovered`), the priority labels
  (`P0`, `P1`, `P2`, `P3`), the `factory` label and kind labels (for example `ops`). A project may rename them; the
  meanings stay.
- `{NOTIFY_CHANNEL}`: how one role tells another a ticket is ready, and how every role
  announces that it is online or shutting down (a message to a named session, a tracker
  comment, a chat channel).
- `{RESTART_PATHS}`: the list of paths whose change needs a service or container rebuild, pull
  or restart to take effect, and which of them the project deploys automatically.
- `{REVIEW_COMMAND}` (optional): a command the `reviewer` runs for a correctness and security
  pass over a PR; its findings block approval.
- `{TEST_COMMAND}` and `{PR_COMMAND}`: the commands that run the project's tests and open and
  merge a pull request, and the project's rules for them (signed commits, automerge, required
  checks).
- `{HEARTBEAT_MINUTES}` (optional, default 10): how often a session holding `claimed` refreshes
  its heartbeat; a claim is stale after three times this.
- `{WIP_LIMITS}` (optional, default none): the most tickets allowed at `in progress` and at
  `in review` at once.
- Any standing approvals from the owner (for example "bugs may be fast-tracked without asking").

To set a project up (wrapper skill, labels, validation), use `agent-roles:setup`.

## Issue status
A ticket's tracked status must always reflect the true current state
of the work, not just be updated at the end of a session or a chunk.
Ownership and state are tracked by two kinds of label:
- `claimed` — a session is **actively** working on this ticket right now,
  in the current turn or session. It is not a persistent ownership marker
  across the specifier → planner → worker pipeline, and it does not stay
  on just because a lifecycle label (`spec`, `planned`, etc.) implies the
  ticket is "assigned to" an agent for a later phase. The moment a session
  stops actively working on the ticket — it finished the phase it was
  doing and moved to a different ticket, the session ended, or it was
  told to stop — it must release `claimed` in that same turn, regardless
  of which lifecycle label the ticket is left carrying. An unclaimed
  ticket sitting at `planned` (or any other lifecycle stage) is normal
  and expected: it means the ticket is at that stage and nobody is
  currently working on it, not that it's abandoned.
- A lifecycle label saying what the work is doing. Issues move through a
  strict, sequential lifecycle that agents must not skip or bypass:
  `in spec` → `spec` → `in planning` → `planned` → `in progress` →
  `in review` → `verification` (when a live test is still needed) → ticket closed.
  `in review` is a ticket whose PR is open and waits for, or is under, review by a `reviewer`;
  every ticket that produces a PR passes through it, `fast-track` tickets included. `ops`
  tickets have no PR and never enter it.
  `verification` is a ticket whose change has merged but still waits for a live test or for its
  `ops` ticket; it stays open until that is confirmed. `blocked` marks a ticket whose
  **Depends on:** line names another ticket that is still unresolved; it sits alongside the
  lifecycle label and does not replace it, and a `blocked` ticket is not started.
  Each lifecycle label replaces the previous one — an issue carries at most
  one lifecycle label at a time (plus `claimed`).
  `claimed` + the lifecycle label together say whether a session is actively
  on a ticket right now, and if so, what it's doing — not who owns it long-term.
- **`ops` tickets skip spec and planning.** An `ops` ticket (operational work with no code
  change to PR: deploying a service, a restart, a configuration change) has no
  `in spec`, `spec`, `in planning` or `planned` stage. It carries no lifecycle label until a
  session claims it (`claimed` and `in progress`), and moves to `verification` when only the
  owner's confirmation is left (or is closed when nothing is). The ticket text is the plan.
- **`fast-track` marks a ticket that skips spec and planning and is ready for dispatch.** It
  is a flag, not a lifecycle label, and it never replaces one. Whoever fast-tracks a ticket
  applies `fast-track` in the same turn, so every role can see the ticket is ready:
  - The owner's OK is required: an explicit OK for that ticket or batch, or a standing OK
    recorded in the project's instructions (for example bugs and `ops` tickets that need no
    spec or plan). Note the waiver in a comment on the ticket.
  - A ticket that carries `fast-track` has no `in spec`, `spec`, `in planning` or `planned`
    stage; the ticket text is the plan. The `dispatcher` routes it (see Agent Roles).
  - A `worker` that picks the ticket up applies `claimed` and `in progress` and removes
    `fast-track` in that same turn, as a lifecycle label is replaced. A ticket that is back to
    needing a spec or plan loses `fast-track`.
  - `blocked` still applies: a `blocked` ticket is not dispatched, even with `fast-track`.
  - **Every `ops` ticket also carries `fast-track`**, because it skips spec and planning and is
    always ready for dispatch. Whoever files it (a `reviewer` after a merge, a `reporter`, the
    owner) applies `ops` and `fast-track` together, and verifies both took. The `dispatcher`
    adds a missing `fast-track` when it finds an unclaimed `ops` ticket. A session that takes
    an `ops` ticket removes `fast-track` when it claims it (`claimed` and `in progress`), as a
    `worker` does. An `ops` ticket goes to a `verifier` session that takes only `ops` and
    `verification` tickets (called the `ops-verifier` here), never to a `worker`.

### Claiming and releasing `claimed`
- Claiming an issue: apply the `claimed` label (create it if the tracker
  doesn't have one yet) in the same turn you decide to work an issue —
  before doing any other work on it (reading code, planning, editing).
  Check for an existing `claimed` label before starting work on any issue,
  and pick a different one if it is present — an unclaimed issue is fair
  game for another agent to pick up, a `claimed` one means a session is
  actively on it right now. Re-read the labels right before claiming, because another
  session may have claimed the ticket since you last looked.
- Releasing an issue: release `claimed` the same turn you stop
  actively working the issue, whatever the reason — the phase you were
  doing is done and you're moving to a different ticket, the session is
  ending, you were told to stop, or the issue was handed off, abandoned,
  or closed. Do not leave `claimed` on as a placeholder for "I (or my
  role) will come back to this" or "this is still assigned to the
  pipeline" — if no session is actively working the ticket in this
  moment, it must not carry `claimed`, full stop. The one explicit
  exception is the blocked-specifier case in the Agent Roles section
  below: `claimed` stays on while an issue sits at `in spec` waiting on
  the owner to answer open questions.

### Heartbeats
A session that holds `claimed` shows it is alive, so a dead session's ticket can be recovered.
- It keeps exactly one comment on the ticket headed `Heartbeat`, created when it claims and
  edited in place after that (format in `templates/messages.md`): role, session name, UTC time,
  state, and the branch or PR when there is one.
- It refreshes the comment at least every `{HEARTBEAT_MINUTES}`.
- A claim is **stale** when its heartbeat is older than three times `{HEARTBEAT_MINUTES}`, or
  when no heartbeat has appeared that long after `claimed` was applied.
- State `waiting-on-owner` marks a claim as not stale: a `specifier` waiting at `in spec`, or a
  `verifier` waiting for a human. Such a claim is never recovered; the status report lists it
  with its age.
- When the session releases `claimed` it sets the heartbeat state to `released`.
- The `dispatcher` recovers stale claims (see its skill). The next session to claim a recovered
  ticket reads the last heartbeat and resumes from the branch or PR it names.

### Priorities
A ticket may carry one of `P0`, `P1`, `P2`, `P3`; a ticket with none counts as `P2`. The
`dispatcher` orders its queue by priority, then oldest first. A priority never overrides
`blocked`, `claimed` or the WIP limits.

### Lifecycle transitions
- Apply `in spec` (create it if missing) when you start writing the spec.
  Apply the `spec` label (create it if missing) the same turn the spec is
  fully written and its path is attached to the issue (comment or issue
  body); remove `in spec` and `claimed` in that same turn — writing the
  spec was the active work, and it's now done.
- Apply `in planning` (create it if missing) when you start writing the
  implementation plan; this also means re-claiming the issue (apply
  `claimed`) if a prior session released it after reaching `spec`.
  Remove `spec`. Apply the `planned` label (create it if missing) the
  same turn an issue's implementation plan is fully written and its path
  is attached to the issue; remove `in planning` and `claimed` in that
  same turn.
- Apply `claimed` again when a `worker` session picks up a `planned`
  issue to implement it, and apply the `in progress` label (create it if
  missing) in that same turn, removing `planned`. A worker holds `claimed` and `in progress`
  (and the assignee) while it implements; a session otherwise pausing mid-implementation does
  not release `claimed` or remove `in progress`. When the worker opens its PR it applies
  `in review` (create it if missing), removes `in progress` and `claimed`, and notifies a
  `reviewer`: a worker never merges its own PR, and a ticket with an open PR is at `in review`.
- A `reviewer` claims a ticket at `in review` (re-reading the labels first) and holds `claimed`
  for the length of one review. On **approve** it merges the PR, and then either the ticket
  closes, or it moves to `verification` (remove `in review` and `claimed`, keep it open, and
  merge with no closing keyword so the ticket does not close itself); release `claimed` then in
  either case. On **request changes** it comments the findings, removes `in review`, applies
  `in progress`, releases `claimed` and notifies the `worker`, which re-claims the ticket as
  `in progress`, pushes fixes to the same PR and returns the ticket to `in review`. Each
  request-changes comment begins `Review round <k>`. After the round 3 comment the ticket is not
  sent back: the `reviewer` applies `needs-input`, leaves the ticket at `in review`, unclaimed,
  with a comment listing the unresolved points, and tells the owner.
- Clear `blocked` as soon as a ticket's dependencies clear. Whenever a PR merges and its ticket
  closes or moves to `verification`, the `reviewer` that merged it finds every open issue whose
  **Depends on:** line names that ticket, re-checks all of that issue's dependencies, reads the
  issue's plan for any gate beyond the **Depends on:** line, removes `blocked` from those with
  nothing unresolved left, and comments that it was unblocked by the ticket.

### A change that needs a restart produces an `ops` ticket
A merged change does not reach a running service until its container is rebuilt, pulled or
restarted, unless the project deploys it automatically. So a change that needs a rebuild, pull
or restart to take effect results in an `ops` ticket, which is tracked, claimed and confirmed
like any other work.

**What needs a restart.** A change touching any path in `{RESTART_PATHS}`: typically the code
the service images run, the inputs that build those images (dependency manifests, Dockerfiles),
deployment files, and runner configuration. Changes to tests or docs only need no restart. A
project that deploys some services automatically names them in `{RESTART_PATHS}`; for a change
that reaches only those, the **Deployment impact** says so and no `ops` ticket is filed.

**Deployment impact.** Every spec and every plan has a **Deployment impact** section: "none",
or the containers and hosts that need a rebuild, pull or restart, by `{RESTART_PATHS}`. The
specifier fills it in the spec, the planner carries it into the plan, and the plan's gate names
it. A spec for a change under the listed paths that says "none" is an error found at review.

**Who requests the ops ticket, and when.** The `reviewer` requests it right after it merges the PR,
because it then has the merged commit. A `worker` or `reviewer` also requests one when the change
turns out to need a restart the plan did not name. The `reporter` files it (see Ticket creation
belongs to the `reporter`), from the request, which carries what follows. The ticket:
- is kind `ops` and claimed by nobody until someone takes it;
- names the PR, the original ticket and the merged commit;
- names the containers and hosts and what to run (pull, restart, a command, a config change);
- says how to confirm the new version is live (the commit the service reports, the image tag, a
  health check).

**Linking and closing.** The `reviewer` merges the PR with no closing keyword and comments the
ops ticket's number on the original ticket. The original ticket goes to `verification` (remove
`in review` and `claimed`, keep it open) and stays there until the ops ticket is done and the
new version is confirmed live; then the `verifier` closes it. A ticket whose PR needs no restart
closes as before.

## Agent Roles
Agents are assigned named roles that dictate and limit their behavior.

**Agents with an assigned role must always use the Superpowers skills**
(`superpowers:*`) for their work. Check for and invoke the applicable skill
before acting, and follow it. For example: `brainstorming` for specs,
`writing-plans` for plans, `executing-plans` / `subagent-driven-development`
with `test-driven-development` for implementation, `systematic-debugging`
for bugs, `verification-before-completion` before claiming anything is done,
and `finishing-a-development-branch` / `requesting-code-review` before
merging. Where a Superpowers skill conflicts with this skill or the project's instructions,
this skill and the project's instructions win.

**All agents are responsible for ensuring that the local `main` is up to date after merging
a PR** (a PR you opened that merges, or one you merged): fast-forward the main checkout with
`git -C <main checkout> fetch origin` and `git -C <main checkout> merge --ff-only origin/main`,
without switching its branch. If it cannot fast-forward (uncommitted changes in the way, or it
is not on `main`), do not stash, reset or discard anything there; tell the owner.

**Presence announcements.** Every agent with an assigned role announces itself to the other
agents in the project, automatically, without waiting to be asked, through `{NOTIFY_CHANNEL}`:
- **Online:** as soon as the role is assigned (before taking any ticket), send a message to
  every other role session in the project saying `<role> online` (with its name, for example
  `worker-2`, and what it is ready for). This is in addition to the role-specific notifications
  below (for example a `worker` telling the `dispatcher` it is ready to take tickets), and a
  message can serve both when it says both.
- **Shutting down:** when the agent is told to shut down or stop (by the owner, or because its
  session is ending), send a message to the same recipients saying `<role> shutting down`
  before it stops. If it holds a ticket, release it first as the Issue status section requires
  (`claimed` is released in the same turn), and name the ticket and its state in the message so
  another session can pick it up. A `worker` that is mid-implementation says where the work
  stands (branch, PR) instead of leaving it to be inferred.
- **Recipients** are the other agents currently online in the project, whatever their roles. If
  `{NOTIFY_CHANNEL}` can address sessions, send to each; if it is a shared channel, post once.
  An agent that cannot tell who is online sends to the roles it normally hands off to and
  tells the owner it could not reach the rest. A failed send is reported to the owner, not
  silently dropped, and does not stop the agent from starting or shutting down.
- Announcements carry no ticket content beyond the ticket number and state, and no credentials.


**Ticket creation belongs to the `reporter`.** No other role creates a ticket (an issue, or a
tracker item of any kind), whatever the reason: follow-up work found mid-task, an `ops` ticket,
the `factory` ticket, a failed run. It sends the `reporter` a *File request* (see
`templates/messages.md`) through `{NOTIFY_CHANNEL}` and carries on; it does not wait for the
ticket. The `reporter` files it with the labels the request names, and tells the requester the
number. If no `reporter` is online, the requester tells the owner and still does not file it.
Comments and label changes on existing tickets stay with the role that holds them.

## Role index
Each role has its own skill. After this skill, load the skill for your assigned role; it holds
that role's rules and nothing else. Hand-off, online and shutting-down messages use the formats
in `templates/messages.md`.

- `reporter` (`agent-roles:reporter`): the only role that files tickets (including `ops` and
  `factory`, on request); attaches diagnostics, fast-tracks.
- `specifier` (`agent-roles:specifier`): writes specifications with the owner.
- `planner` (`agent-roles:planner`): writes implementation plans from specifications.
- `dispatcher` (`agent-roles:dispatcher`): queues tickets by priority and sends them to workers;
  routes `ops` tickets; recovers stale claims; keeps WIP limits; posts the status report.
- `worker` (`agent-roles:worker`): implements tickets and opens their PRs; moves them to `in review`.
- `reviewer` (`agent-roles:reviewer`): reviews every PR against the spec and plan, merges it, and
  requests `ops` tickets from the `reporter`.
- `verifier` (`agent-roles:verifier`): closes tickets at `verification`; the `ops-verifier` is a
  `verifier` that takes only `ops` and `verification` tickets.

`reporter`, `dispatcher` and `verifier` have no architecture-documentation duty.
