# Split the roles skill into per-role skills and add templates

Status: approved by the owner. Target release: 1.2.0.

## Problem

`skills/roles/SKILL.md` is one 328-line skill. Every agent loads every role's rules, whatever its
role. Adding a role or a stage means editing the same file, and hand-off messages and ticket
bodies have no fixed format, so roles cannot parse each other reliably.

## Goals

1. Each role loads only its own rules plus a shared core.
2. Existing wrapper skills that load `agent-roles:roles` keep working unchanged.
3. Hand-off messages, specs, plans, ops tickets and verification records have templates.
4. No change in behaviour: the split moves rules, it does not edit them.

## Non-goals

New roles, new lifecycle stages, new labels, any change to the rules themselves. Those are later
areas (quality gates, resilience, bootstrap).

## Design

### Skills

| Skill | Holds |
| --- | --- |
| `roles` (core, kept) | Configuration; Issue status; Claiming and releasing `claimed`; Lifecycle transitions; "A change that needs a restart produces an `ops` ticket"; the Superpowers requirement; the main-checkout fast-forward rule; Presence announcements; a role index |
| `reporter` | the `reporter` rules |
| `specifier` | the `specifier` rules |
| `planner` | the `planner` rules |
| `dispatcher` | the `dispatcher` rules, including `ops` routing and the `fast-track` poll |
| `worker` | the `worker` rules, including `worker-{#}` priority and the post-merge `ops` ticket |
| `verifier` | the `verifier` rules, including the `ops-verifier` mode |

Each role skill starts with one instruction: load `agent-roles:roles` first. Its `description`
names the role so the harness selects it when an agent is assigned that role. The core's role
index lists each role in one line and names its skill; it does not repeat the rules.

Where a rule involves two roles (for example the dispatcher routing `ops` tickets to the
`ops-verifier`), the full rule stays with the role that acts, and the other role's skill carries a
one-line pointer.

### Templates

Each sits beside the skill that owns it.

| File | Content |
| --- | --- |
| `skills/specifier/templates/spec.md` | Problem, design, **Architecture impact**, **Deployment impact**, open questions, owner approval line |
| `skills/planner/templates/plan.md` | Tasks, **Deployment impact** carried from the spec, architecture-document task when impact is not "none", gate |
| `skills/worker/templates/ops-ticket.md` | PR, original ticket, merged commit, containers and hosts, what to run, how to confirm live; labels `ops` and `fast-track` |
| `skills/verifier/templates/verification.md` | What was checked, command, output, expected result, pass or fail, who decided |
| `skills/roles/templates/messages.md` | Hand-off (`#<n> <state>: <one line>`, ticket number first), `<role> online`, `<role> shutting down` with held ticket and state |

Templates carry no credentials and no ticket content beyond number and state in messages.

### Consistency check

`scripts/check.sh` exits non-zero when:
- a role named in the core's role index has no `skills/<role>/SKILL.md`;
- a skill's frontmatter `name` differs from its folder name;
- the `version` in `plugin.json` and `marketplace.json` differ, or has no CHANGELOG heading;
- a role skill lacks the load-the-core instruction.

## Migration table

The implementation PR includes a table mapping every rule bullet in the current Agent Roles
section to its new location. A reviewer confirms by diff that each rule appears exactly once
and its wording is unchanged. Core sections keep their text in place.

## Architecture impact

Documents the new layout in README ("What is in the skills" and "Layering"). No other
architecture documents exist.

## Deployment impact

None. Users take the change by updating the plugin. Existing wrappers need no edit.

## Compatibility and versioning

`agent-roles:roles` keeps its name and every core rule, so wrappers keep working. The role rules
leave it, so a harness that loads only `roles` and never the role skills loses them: the core's
role index and the Superpowers-style "load your role skill" instruction cover this, and the
CHANGELOG states it. Release 1.2.0, tagged `v1.2.0`; manifests change together.

## Acceptance

- `scripts/check.sh` passes.
- The migration table shows no rule lost, duplicated or reworded.
- `/plugin install` lists seven skills; each role skill loads with the core.
- README and CHANGELOG describe the layout and the 1.2.0 change.

## Open questions

None.

## Owner approval

Approved by the owner on 2026-12-10.
