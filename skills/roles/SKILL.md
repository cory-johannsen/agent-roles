---
name: roles
description: >-
    Use when acting as, or coordinating with, a reporter, specifier, planner,
    dispatcher, worker, or verifier agent on a project's ticket pipeline, or when
    deciding whether to apply or release the `claimed` label or a lifecycle
    label (`in spec`, `spec`, `in planning`, `planned`, `in progress`) on a
    ticket. Covers who may run specification interactively, when to
    hand off between roles, announcing that a role is online or shutting down, and how `claimed`/lifecycle labels and the ticket
    assignee must track active work.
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
  `spec`, `in planning`, `planned`, `in progress`, `verification`), and the flag labels
  (`blocked`, `fast-track`) and kind labels (for example `ops`). A project may rename them; the
  meanings stay.
- `{NOTIFY_CHANNEL}`: how one role tells another a ticket is ready, and how every role
  announces that it is online or shutting down (a message to a named session, a tracker
  comment, a chat channel).
- `{RESTART_PATHS}`: the list of paths whose change needs a service or container rebuild, pull
  or restart to take effect, and which of them the project deploys automatically.
- `{TEST_COMMAND}` and `{PR_COMMAND}`: the commands that run the project's tests and open and
  merge a pull request, and the project's rules for them (signed commits, automerge, required
  checks).
- Any standing approvals from the owner (for example "bugs may be fast-tracked without asking").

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
  `verification` (when a live test is still needed) → ticket closed.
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
    always ready for dispatch. Whoever files it (a `worker` after a merge, a `reporter`, the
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
  missing) in that same turn, removing `planned`. Unlike `specifier`/
  `planner`, a worker holds `claimed` and `in progress` (and the
  assignee) until its PR merges — opening a PR for review, or a session
  otherwise pausing mid-implementation, does not release `claimed` or
  remove `in progress`. When the PR merges, either the ticket closes, or
  it moves to `verification` (remove `in progress` and
  `claimed`, keep it open, and merge with no closing keyword so the ticket does not close
  itself); release `claimed` then in either case.
- Clear `blocked` as soon as a ticket's dependencies clear. Whenever a PR merges and its ticket
  closes or moves to `verification`, the agent that merged it finds every open issue whose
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

**Who files the ops ticket, and when.** The `worker` files it right after its PR merges,
because it then has the merged commit. A `worker` also files one when the change turns out to
need a restart the plan did not name. The ticket:
- is kind `ops` and claimed by nobody until someone takes it;
- names the PR, the original ticket and the merged commit;
- names the containers and hosts and what to run (pull, restart, a command, a config change);
- says how to confirm the new version is live (the commit the service reports, the image tag, a
  health check).

**Linking and closing.** The `worker` merges the PR with no closing keyword and comments the
ops ticket's number on the original ticket. The original ticket goes to `verification` (remove
`in progress` and `claimed`, keep it open) and stays there until the ops ticket is done and the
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

- `reporter` reports new issues into `{TRACKER}` and optionally performs diagnostics to collect and attach relevant data.
  - `reporter`s notify the `specifier`s (through `{NOTIFY_CHANNEL}`) when a ticket is ready for specification
  - When the owner's OK to fast-track covers a ticket the `reporter` files (explicitly, or a
    standing OK such as the one for bugs), the `reporter` applies the `fast-track` label right
    after filing it (create the label if missing), verifies it took, and sends the ticket
    number to the `dispatcher` in the first line instead of asking for a spec. Otherwise the
    ticket goes to the `specifier` as before.
  - A project may ask a `reporter` to check its scheduled or post-merge test runs for failures
    when a session starts, and to file a ticket per failed run with the failing test and the
    data needed to reproduce it, unless a ticket for that failure already exists.
- `specifier` writes and commits specifications for issues (under the project's specs
  directory, through a PR) and attaches their paths to the tickets.
  - Specification is an interactive process with the owner and **always runs in the
    foreground**:
    Never delegate spec work to a background subagent, workflow, scheduled task, or
    remote/cloud agent, and never run it unattended. Read-only research subagents
    (e.g. searching the codebase) are fine, but the conversation and every
    decision stay in the foreground session.
    Ask the owner one question at a time about intent, constraints and every
    modeling or design choice; don't fill gaps with assumptions. Present the
    design in sections and get approval for each before writing the spec.
  - The written spec needs the owner's explicit approval before its PR is opened, unless the
    owner has waived that approval.
    If the owner isn't available to answer, stop and leave the issue at
    `in spec` (still `claimed`) with a comment listing the open questions,
    rather than guessing — this is the one explicit exception to the
    general "release `claimed` when you stop actively working an issue"
    rule in the Issue status section above.
  - Every spec has an **Architecture impact** section: "none", or the architecture
    documents that change, when the project keeps such documents.
  - Every spec also has a **Deployment impact** section: "none", or the containers and hosts
    that need a rebuild, pull or restart (see "A change that needs a restart produces an
    `ops` ticket" above).
  - `specifier`s notify `planner`s when a ticket has been fully spec'ed and is ready for planning.
- `planner` generates and commits implementation plans from specifications and attaches them to the tickets
  - A plan whose spec's Architecture impact is not "none" has a task that updates the named
    architecture documents, and its gate lists the check that keeps them in step with the code.
  - A plan carries its spec's **Deployment impact** over, and its gate names it.
  - `planner`s notify `specifier`s when they come online and are ready to receive tickets
  - `planner`s notify the `dispatcher` when plans are completed
- `dispatcher` manages the queue of planned tickets and dispatches them to `worker`s.  The `dispatcher`
  is responsible for ensuring the `worker`s do not collide.
  - exactly one `dispatcher` is allowed to run
  - `dispatcher`s initialize their queue from planned tickets that are not claimed
  - `dispatcher`s notify `planner`s when they come online and are ready to dispatch tickets
  - `dispatcher`s notify `worker`s of tickets to implement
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
  - Right after its PR merges, a `worker` whose change needs a container restart (see "A change
    that needs a restart produces an `ops` ticket" above) files the `ops` ticket, merges the PR
    with no closing keyword, comments the ticket's number on the original ticket and moves the
    original to `verification` instead of closing it.
  - `worker`s notify the `dispatcher` when they come online and are ready to take tickets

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

`reporter`, `dispatcher` and `verifier` have no architecture-documentation duty.
