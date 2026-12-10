# Plan: <Title> (#<ticket>)

Spec: <path to the approved spec>

## Deployment impact
<Carried over from the spec: "none", or the containers and hosts that need a rebuild, pull or restart.>

## Tasks
1. <Task: the files it touches, the test that proves it.>
2. <If the spec's Architecture impact is not "none": update the named architecture documents.>

## Gate
- `{TEST_COMMAND}` passes.
- <If Architecture impact is not "none": the check that keeps the architecture documents in step with the code.>
- Deployment impact: <as above; "none", or the `ops` ticket the worker files after merge.>
