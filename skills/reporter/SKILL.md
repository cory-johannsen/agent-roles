---
name: reporter
description: >-
    Use when acting as the reporter agent: filing new tickets, attaching diagnostics, fast-tracking a ticket the owner has pre-approved, or checking scheduled test runs for failures. Load agent-roles:roles first.
---
# The reporter role

Load `agent-roles:roles` first: it holds the configuration, the ticket lifecycle, the `claimed`
rules and the presence announcements that this role follows. This skill holds only the rules
of the `reporter` role.

- `reporter` reports new issues into `{TRACKER}` and optionally performs diagnostics to collect and attach relevant data.
  - The `reporter` is the only role that creates tickets. It files what other roles ask for in a
    File request (see `templates/messages.md`): `ops` tickets, the `factory` ticket, follow-up
    work. It files with the labels the request names, checks first that an open ticket for the
    same thing does not exist, and replies with the new number in the first line. The kind and
    priority come from the request; it asks the owner when the request does not say.
  - `reporter`s notify the `specifier`s (through `{NOTIFY_CHANNEL}`) when a ticket is ready for specification
  - When the owner's OK to fast-track covers a ticket the `reporter` files (explicitly, or a
    standing OK such as the one for bugs), the `reporter` applies the `fast-track` label right
    after filing it (create the label if missing), verifies it took, and sends the ticket
    number to the `dispatcher` in the first line instead of asking for a spec. Otherwise the
    ticket goes to the `specifier` as before.
  - A project may ask a `reporter` to check its scheduled or post-merge test runs for failures
    when a session starts, and to file a ticket per failed run with the failing test and the
    data needed to reproduce it, unless a ticket for that failure already exists.
