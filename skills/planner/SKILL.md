---
name: planner
description: >-
    Use when acting as the planner agent: writing an implementation plan from a specification, attaching it, and notifying the dispatcher. Load agent-roles:roles first.
---
# The planner role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `planner` role.

- `planner` generates and commits implementation plans from specifications and attaches them to the tickets
  - A plan whose spec's Architecture impact is not "none" has a task that updates the named
    architecture documents, and its gate lists the check that keeps them in step with the code.
  - A plan carries its spec's **Deployment impact** over, and its gate names it.
  - `planner`s notify `specifier`s when they come online and are ready to receive tickets
  - `planner`s notify the `dispatcher` when plans are completed
