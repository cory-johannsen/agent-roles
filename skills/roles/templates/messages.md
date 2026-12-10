# Message formats

The ticket number is in the first line. Messages carry no ticket content beyond number and
state, and no credentials.

Hand-off:
    #<n> <state>: <one line, for example "spec ready for planning" or "implement now">

Online:
    <role> online (<name, for example worker-2>): ready for <what>

Shutting down:
    <role> shutting down (<name>): <"holding nothing" | "#<n> at <state>; branch <b>, PR <link>">

In review (worker to reviewer):
    #<n> in review: PR <link>

Changes requested (reviewer to worker):
    #<n> changes requested: review round <k>, see comment
