---
name: <project>-roles
description: >-
    Use when acting as a reporter, specifier, planner, dispatcher, worker, reviewer or verifier on
    <project>'s ticket pipeline. Supplies <project>'s configuration for the agent-roles skills.
---
# <project> roles

Load `agent-roles:roles` first, then the skill for your role. This skill only supplies
<project>'s settings and rules; it does not repeat theirs.

## Configuration
- `{TRACKER}`: <tracker, and the CLI or API used to read and write tickets, labels, comments and PRs>
- `{LABEL_CLAIMED}` and the other label names: <default names, or the renames>
- `{NOTIFY_CHANNEL}`: <how roles message each other and announce online and shutting down>
- `{RESTART_PATHS}`: <paths whose change needs a rebuild, pull or restart; which deploy automatically>
- `{REVIEW_COMMAND}`: <command, or "none">
- `{TEST_COMMAND}`: <command>
- `{PR_COMMAND}`: <commands to open and merge a PR, and the rules: signed commits, automerge, required checks>
- `{HEARTBEAT_MINUTES}`: <number, or "default (10)">
- `{WIP_LIMITS}`: <limits for `in progress` and `in review`, or "none">
- Standing approvals: <for example "bugs may be fast-tracked without asking", or "none">

## Project rules
<Rules specific to <project>. No credentials.>
