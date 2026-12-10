# Migration, 2.1.0 to 2.2.0

Additive (spec: `docs/specs/2026-12-10-setup-skill.md`). No rule was changed; existing projects
need do nothing.

| Added | Where |
| --- | --- |
| `agent-roles:setup` skill | `skills/setup/SKILL.md` |
| Wrapper template | `skills/setup/templates/wrapper.md` |
| Label list with colours and descriptions | `skills/setup/labels.md` |
| Validation | `skills/setup/scripts/validate.sh` |
| Pointer to the setup skill | core, before Issue status |

To check an existing project, run `skills/setup/scripts/validate.sh <your wrapper skill>` from the
project's repository.
