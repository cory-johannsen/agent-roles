# Message formats

The ticket number is in the first line. Messages carry no ticket content beyond number and
state, and no credentials.

Hand-off:
    #<n> <state>: <one line, for example "spec ready for planning" or "implement now">
A hand-off is acted on at once; the receiving session does not ask for confirmation (see the
`worker` role for the exceptions).

File request (any role to the reporter; the only way a ticket is created):
    file request: <one-line title>
    kind: <bug | feature | ops | factory | follow-up>; priority: <P0-P3, or none>
    context: <originating ticket #<n>, PR link, merged commit, and what to do or check>
Reply from the reporter:
    #<new n> filed: for <requester>, from #<origin>

Online:
    <role> online (<name, for example worker-2>): ready for <what>

Shutting down:
    <role> shutting down (<name>): <"holding nothing" | "#<n> at <state>; branch <b>, PR <link>">

In review (worker to reviewer):
    #<n> in review: PR <link>

Changes requested (reviewer to worker):
    #<n> changes requested: review round <k>, see comment

Heartbeat (one comment per claimed ticket, edited in place; also the dispatcher's on the `factory` ticket):
    Heartbeat
    role: <role> (<session name>)
    time: <UTC, ISO 8601>
    state: working | waiting-on-owner | released
    branch/PR: <branch or link, when there is one>

Stale claim recovered (comment on the ticket):
    Recovered stale claim: last heartbeat <time> by <session>; no answer within <n> minutes.
    Label left at <lifecycle label>; resume from <branch/PR>.

Status report (comment on the `factory` ticket):
    Status <UTC date>
    stages: <stage>: <count> ...
    claims: #<n> <role> <age> ...
    attention: stale #..., needs-input #..., waiting-on-owner #... (age)
    review rounds: #<n> round <k> ...
    last 7 days: <closed or verification count>
