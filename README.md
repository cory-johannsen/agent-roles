# agent-roles

A skill that gives AI coding agents named roles and a ticket lifecycle, for projects where several
agent sessions work one issue tracker at the same time.

The roles are `reporter`, `specifier`, `planner`, `dispatcher`, `worker`, `reviewer` and `verifier`.
A ticket moves `in spec` → `spec` → `in planning` → `planned` → `in progress` → `in review` →
`verification` → closed, and
a `claimed` label says that a session is working on it right now. The skill tells each role what it
may do, when it hands a ticket to the next role, and how the labels must track the real state of the
work so that concurrent sessions do not collide.

## Install

Claude Code:

```
/plugin marketplace add cory-johannsen/agent-roles
/plugin install agent-roles@agent-roles
```

The skill then appears as `agent-roles:roles`. Update with `/plugin marketplace update agent-roles`.

Other harnesses that load skills from a directory: copy or clone this repository and point the
harness at `skills/` (the folder containing the skill folders).

## Skills

| Skill | Holds |
| --- | --- |
| `agent-roles:roles` | the shared core: configuration, lifecycle, `claimed` rules, restart/`ops` rule, presence, role index |
| `agent-roles:setup` | one-time project setup: wrapper skill, labels, validation |
| `agent-roles:reporter`, `specifier`, `planner`, `dispatcher`, `worker`, `reviewer`, `verifier` | the rules of that one role; each loads the core first |

Templates sit beside their skill: spec, plan, ops ticket, verification record and message formats.
Run `scripts/check.sh` to check that the skills, manifests and changelog agree.

## What is in the core, `skills/roles/SKILL.md`

- the roles and their hand-offs;
- the lifecycle labels and the rules for applying and releasing `claimed`;
- `blocked`, `fast-track` and `ops` tickets (operational work that skips spec and planning);
- heartbeats, stale-claim recovery, `P0`-`P3` priorities, WIP limits, a status report and
  dispatcher takeover;
- presence announcements: every role tells the other agents when it comes online and when it
  shuts down;
- the rule that specification is interactive and runs in the foreground;
- the requirement that every role uses the Superpowers skills;
- "a change that needs a restart produces an `ops` ticket", with a Deployment impact section in
  every spec and plan.

## Setting up a project

Run `agent-roles:setup` once in a project. It detects your test command, restart paths, tracker and
PR commands and asks you to confirm each, writes `.claude/skills/<project>-roles/SKILL.md` (it never
overwrites an existing one; it shows a diff), lists the missing labels and creates them on GitHub only
after you confirm, and runs `skills/setup/scripts/validate.sh`. On other trackers it gives you the
label list to create by hand.

## Unattended workers

A `worker` treats a `dispatcher` hand-off as an instruction and starts without asking for
confirmation. Tool-permission prompts are a separate matter that the plugin cannot change: run
`worker` sessions with a permission mode or allowlist that covers the project's tests, `git`,
PR and tracker commands (Claude Code: `--permission-mode`, or `permissions.allow` in
`.claude/settings.json`), and keep them in isolated working copies. `agent-roles:setup` reminds you.

## Configuration

`skills/roles/SKILL.md` has a **Configuration** section. A project supplies:

| Name | What it is |
| --- | --- |
| `{TRACKER}` | the issue tracker and how an agent reads and writes tickets, labels and pull requests |
| label names | `claimed`, the lifecycle labels, `blocked`, `fast-track`, `ops` (rename them if you like) |
| `{NOTIFY_CHANNEL}` | how one role tells another a ticket is ready |
| `{RESTART_PATHS}` | the paths whose change needs a rebuild, pull or restart, and which are deployed automatically |
| `{HEARTBEAT_MINUTES}` (optional, 10) | how often a session holding `claimed` refreshes its heartbeat; stale after three times this |
| `{WIP_LIMITS}` (optional) | the most tickets at `in progress` and at `in review` at once |
| `{REVIEW_COMMAND}` (optional) | a correctness and security pass the `reviewer` runs over each PR |
| `{TEST_COMMAND}`, `{PR_COMMAND}` | the commands that run the tests and open and merge a pull request |

Credentials never go in the skill or in a ticket.

## Layering your project on top

Keep this skill unchanged and add a thin wrapper skill in your project that
1. tells the agent to read this skill first, and
2. states your own configuration and project rules (the tracker's API, the real restart paths,
   test and review conventions, the owner's standing approvals).

The wrapper must not repeat this skill's text; when this skill is updated, the project takes the
new version and its own rules stay as they are. To take updates, update the plugin; the wrapper is
a separate skill in your project, so it is untouched.

## Versioning

Releases are tagged `vX.Y.Z` and listed in [CHANGELOG.md](CHANGELOG.md). The version lives in both
`.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` and must match. To pin, check out
a tag or record the commit you installed from.

## Requirements

An agent harness that loads skills (`SKILL.md` with a name and description), and the
[Superpowers](https://github.com/obra/superpowers) skills, which the roles use.

## License

[MIT](LICENSE), named in the `license` field of both manifests.
