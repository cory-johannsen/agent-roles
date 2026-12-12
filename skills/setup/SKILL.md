---
name: setup
description: >-
    Use when setting up a project to use the agent-roles skills for the first time, or when a
    project's wrapper skill, labels or settings need to be generated, checked or repaired. Detects
    the project's settings and confirms each with the owner, writes the project's wrapper skill,
    creates missing GitHub labels after confirmation, and validates the setup.
---
# Setting up a project

Not a role: run once per project by the owner or a `reporter`. Load `agent-roles:roles` first;
its Configuration section names every setting this skill collects. Nothing here sends project
data anywhere, and no credentials go into the wrapper, the label list or any output.

1. **Detect, then confirm one at a time.** Inspect the repository (local files only) for likely
   answers and propose each as a default; ask the owner to confirm or correct, one setting per
   question:
   - `{TEST_COMMAND}` from the Makefile and CI files;
   - `{RESTART_PATHS}` from Dockerfiles and compose files;
   - `{TRACKER}` from the git remote;
   - `{PR_COMMAND}` from the repository's conventions.
   Ask outright for what cannot be detected: `{NOTIFY_CHANNEL}`, `{REVIEW_COMMAND}` (optional),
   `{HEARTBEAT_MINUTES}` and `{WIP_LIMITS}` (optional, offer the defaults), and the owner's
   standing approvals.
2. **Write the wrapper** to `.claude/skills/<project>-roles/SKILL.md` from
   `templates/wrapper.md`, filling in every setting. It never restates text from the core.
3. **Never overwrite.** If the wrapper exists, show a diff of what would change and apply only
   what the owner approves, so hand-written project rules survive.
4. **Labels.** `labels.md` lists every label. On GitHub, list the ones that are missing (name,
   colour, description) and ask the owner to confirm the list; create only those, with
   `gh label create <name> --color <colour> --description <description>`. Never edit or delete an
   existing label. On any other tracker, give the owner the same list as a checklist and make no
   tracker writes.
5. **Validate** with `scripts/validate.sh <wrapper> [--no-tracker]`. It prints PASS or FAIL per
   item: the wrapper exists, loads the core and names every required setting, has no template
   placeholders left; on GitHub, `gh` is authenticated and every label exists.
6. **Recommend worker permissions.** A `worker` that stops on a tool-permission prompt defeats
   unattended dispatch. Tell the owner to run `worker` sessions with a permission mode or an
   allowlist that covers the project's `{TEST_COMMAND}`, `{PR_COMMAND}`, `git` and tracker
   commands (for Claude Code: `--permission-mode`, or `permissions.allow` in
   `.claude/settings.json`), scoped to the worker's isolated working copy. Write nothing; the
   owner chooses the mode.
7. **Report** what was written, created and validated, and what the owner still has to do (for
   example start a `reviewer` and a `dispatcher` session, or create labels on another tracker).
