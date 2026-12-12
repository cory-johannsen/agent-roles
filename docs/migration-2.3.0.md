# Migration, 2.2.1 to 2.3.0

One rule changed: only the `reporter` creates tickets. Run a `reporter` session in every project,
or the `ops` and `factory` tickets will not be filed (the requester tells the owner instead).

| Before | Now |
| --- | --- |
| `reviewer` files the `ops` ticket after a merge | `reviewer` sends a File request; the `reporter` files it |
| `dispatcher` creates the `factory` ticket if missing | `dispatcher` asks the `reporter` to file it |
| `worker` files follow-up tickets | `worker` sends a File request |

Project wrapper skills that tell a role to file tickets itself should be updated to match.
