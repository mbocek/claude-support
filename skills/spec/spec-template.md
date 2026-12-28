# {Title}

## Goal
{1–3 sentences: what changes for whom.}

## Repositories
- {Multi-repo workspace only, in the order the steps touch them: `{repo}` — what changes there. Delete the section otherwise.}

## Decisions
- {Each design decision made with the user, one line each — the implementer must not revisit these.}

## Steps
1. **{Step}** — files: `{path}`; interface: `{signature / type}`; follow: `{path:line}`; notes: {only what the pattern does not already show}

## Frozen files
- `{acceptance test or fixture path}` — must not be modified

## Acceptance criteria
- `{command}` passes
- {any other checkable criterion, phrased so it is pass/fail}
- {per changed screen: `{route}` — what the screenshot must show, e.g. "X and Y on one row, styled like {reference screen}"}

## Out of scope
- {What must not be touched or added.}

## Stop and report if
- {Conditions where the implementer must stop instead of improvising — e.g. "the X interface already exists with a different shape".}

## Review focus
- {What the reviewer should check hardest: the risky part of this change.}
- Sensitive surfaces: {trust boundary this change adds or alters — new entry point for external input / authN/Z or validation / secrets / payments / query, command, path or outbound request built from external input / deserialization — or "none"}
