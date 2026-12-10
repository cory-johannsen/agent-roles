---
name: specifier
description: >-
    Use when acting as the specifier agent: writing a ticket's specification interactively with the owner, attaching it, and handing the ticket to the planner. Load agent-roles:roles first.
---
# The specifier role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `specifier` role.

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
  - While it holds `claimed` it keeps its heartbeat (see Heartbeats in the core).
