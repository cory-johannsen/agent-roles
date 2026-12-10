# Bootstrap: a `setup` skill that wires a project to the factory

Status: approved by the owner. Target release: 2.2.0.

## Problem

Adopting the skills means writing a wrapper skill by hand, naming every setting in the core's
Configuration section, and creating about twenty labels in the tracker. Nothing checks the result,
so a missing label or setting shows up later as a stalled ticket.

## Goals

1. Produce a project's wrapper skill from detected facts, confirmed by the owner.
2. Create the required labels on GitHub after the owner confirms them.
3. Validate the setup and report each failure.

## Non-goals

Trackers other than GitHub Issues (the wrapper and a label checklist are generated, the owner
creates the labels), changes to any role's rules, anything that sends project data elsewhere.

## Design

### The skill

`agent-roles:setup` is not a role. It is run once per project by the owner or a `reporter`. The
core gains a short pointer to it.

### Flow

1. **Detect, then confirm one at a time.** Inspect the repository for likely answers and propose
   each as a default; ask the owner to confirm or correct, one question per setting:
   - `{TEST_COMMAND}` from the Makefile and CI files;
   - `{RESTART_PATHS}` from Dockerfiles and compose files;
   - `{TRACKER}` from the git remote;
   - `{PR_COMMAND}` from the repository's conventions.
   Settings that cannot be detected are asked outright: `{NOTIFY_CHANNEL}`, `{REVIEW_COMMAND}`
   (optional), `{HEARTBEAT_MINUTES}` and `{WIP_LIMITS}` (optional, with their defaults), and the
   owner's standing approvals.
2. **Write the wrapper** to `.claude/skills/<project>-roles/SKILL.md` from
   `skills/setup/templates/wrapper.md`. It begins with the instruction to load `agent-roles:roles`
   first, lists the confirmed settings, and has a project-rules section. It never restates text
   from the core.
3. **Never overwrite.** When a wrapper exists, show a diff of what would change and apply only
   what the owner approves, so hand-written rules survive.
4. **Labels.** `skills/setup/labels.md` is the single list of every label with colour and
   description: the lifecycle labels (including `in review`), `claimed`, `blocked`, `fast-track`,
   `needs-input`, `stale-recovered`, `ops`, `factory`, `P0`–`P3`. On GitHub, preview the labels
   that are missing and create them with `gh label create` only after the owner confirms the
   list. Never edit or delete an existing label. On another tracker, write the same list as a
   checklist for the owner.
5. **Validate** with `skills/setup/scripts/validate.sh`, which reports pass or fail per item:
   the wrapper exists, loads the core and names every required setting; on GitHub, `gh` is
   authenticated for the repository and every label in `labels.md` exists.
6. **Report** what was written, created and validated, and what the owner still has to do.

### Safety

- No credentials go into the wrapper, the label list or any output.
- Detection reads local files only; nothing is sent elsewhere.
- The only tracker write is the confirmed label creation.

### Files

| File | Content |
| --- | --- |
| `skills/setup/SKILL.md` | the flow above |
| `skills/setup/templates/wrapper.md` | wrapper skill template with every setting |
| `skills/setup/labels.md` | the label list |
| `skills/setup/scripts/validate.sh` | the validation |

### Consistency check

`scripts/check.sh` also requires: the setup skill exists and passes the frontmatter-name check;
`labels.md` names every lifecycle, flag, kind, priority and other label the core names; the
wrapper template names every setting in the core's Configuration section.

## Architecture impact

README gains a setup section. No other architecture documents.

## Deployment impact

None; users take the change by updating the plugin.

## Compatibility and versioning

Additive: no rule changes, existing projects are unaffected. Release 2.2.0, tagged `v2.2.0`, with
a CHANGELOG entry and a short `docs/migration-2.2.0.md`. `validate.sh` is tested against this
repository's own labels, read-only.

## Acceptance

- `scripts/check.sh` passes, including the new checks.
- `validate.sh` reports each item pass or fail, and fails on a wrapper missing a setting.
- A wrapper generated from the template names every setting in the core's Configuration section.
- CHANGELOG, README and the migration note are updated.

## Open questions

None.

## Owner approval

Approved by the owner on 2026-12-10.
