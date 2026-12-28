---
allowed-tools: Bash, Read, Write, Edit, Grep, Glob, Agent, AskUserQuestion
argument-hint: [what to build | brainstorm-*.md]
description: Design a change with the user on the strong session model and write a spec a cheaper model can execute — feeds /build
disable-model-invocation: true
---

## Context

- Arguments: $ARGUMENTS
- Today: !`date +%Y-%m-%d`
- Session effort: ${CLAUDE_EFFORT}

!`bash ${CLAUDE_SKILL_DIR}/../../scripts/git-context.sh`

## Your task

Agree the design with the user, then write it down as a spec that `implementer` — a cheaper model that executes literally and never designs — can carry out without making a single decision. Everything that needs judgment happens here; `/build` only executes and verifies.

If the session effort above is `low` or `medium`, say so in one line before anything else: design at that level is where the pipeline loses quality, and `/effort high` fixes it. Then carry on.

If `$ARGUMENTS` is empty, ask what to build. If it names a `brainstorm-*.md`, its Core direction and Assumptions are decided; its Open questions get settled here.

Write in the user's language; the spec's headings stay as in the template.

### 1. Understand

Read the code the change touches and the closest analogous implementation in the repo; dispatch `scout` when that means sweeping many files. Then discuss the approach with the user: short exchanges, your recommendation with its trade-offs, their call on anything that is theirs to decide (scope, public contracts, new dependencies, hard-to-reverse steps). Stop discussing once nothing material is open.

### 2. Write the acceptance tests

Where the project has a test framework, write the tests that define "done" yourself, in the project's style — they are the quality bar the cheaper model cannot lower. Run them once: they must fail, and only because the feature is missing — a typo or a broken fixture would send the implementer chasing the wrong thing. List them as frozen in the spec.

### 3. Write the spec

Path: `spec-<short-slug>-<YYYY-MM-DD>.md` in the design-artifact directory `CLAUDE.md` names, following the folder layout it describes, or in the working directory when it names none. Keep the `spec-` prefix: `/build` finds the file by it. Write it in the structure of `${CLAUDE_SKILL_DIR}/spec-template.md` — read it when you start writing. `/build` finds the frozen files by the `## Frozen files` heading and the backticked path on each line, so keep both verbatim. Every step must be executable without judgment: name exact files and signatures, point at a pattern to copy (`path:line`), and say what "done" means as a runnable command. If a step cannot be specified that tightly, the design is not finished — go back to step 1.

Paths are relative to the directory `/build` will run from, which is this one. In a multi-repo workspace every path therefore starts with its repository, every command says where it runs (`cd <repo> && …`), and the steps follow the dependencies: shared library or schema, then services, then clients. Where a consumer can pick up a change only after its dependency is released, `/build` cannot get past that point: write one spec up to the release and a second one for the rest.

A step that changes what a user sees specifies the layout, not just the contents: which controls share a row, how wide each is, how sections are spaced, and an existing screen it must look like (route or `path:line`). "Add a field for X" leaves the placement to wherever the markup happens to fall, and type checks, tests and a code review all pass on a screen nobody would ship. Give each such screen a visual acceptance criterion the build checks on a screenshot.

### 4. Independent review of the spec

Dispatch `code-reviewer` on the spec, not on code. Brief: *"Review this spec for executability by a cheaper model that implements literally: find every place it would have to guess — ambiguous interface, missing pattern reference, criterion that is not pass/fail, step that silently assumes knowledge of the code, missing stop condition, a UI step without a layout or a reference screen. Check the referenced paths and signatures against the repo. Do not review the design direction; it is agreed."* Fix the spec for each finding yourself; a finding that reopens a user decision goes back to the user.

### 5. Hand off

Tell the user, in one short message: the spec path, the frozen test files, and the next step — `/clear`, then `/build <spec path>`. The spec is self-contained; `/build` in this session would re-send the whole design conversation on every turn and lose the cache when it switches model. Do not summarize the spec; they just designed it with you.

Do not implement anything beyond the acceptance tests. Do not commit.
