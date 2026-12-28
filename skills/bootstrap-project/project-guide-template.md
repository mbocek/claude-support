# CLAUDE.md contract template

This template defines the sections a project's `CLAUDE.md` must provide for the skills and the
generic agent set (scout, implementer, code-reviewer, security-reviewer, debugger, fable-consultant) to work
well. They are stack-agnostic by design — this file is where the project supplies the stack. `/bootstrap-project` audits or creates a `CLAUDE.md` against it.

Keep the real file short and factual — it loads into every session, so aim for under ~100 lines,
and every line should change how an agent behaves. Delete any section that does not apply rather
than leaving placeholder prose.

---

```markdown
# CLAUDE.md

## What this is

<!-- 2-4 sentences: what the software does, who uses it, and the shape of the system
     (monolith / microservices / CLI / library; monorepo or not). -->

## Workspace

<!-- Only for a directory that holds several repositories and is not one itself; this file then
     replaces Stack, Commands and Layout, which belong in each <repo>/CLAUDE.md. State:
     - that the root is not a git repository: `git -C <repo> …`, and read <repo>/CLAUDE.md first
     - one line per repository: what it is, stack, port
     - the checks to run per repository or group of repositories before a change is done
     - the order for a change that spans repositories, and how a shared library is released -->

## Stack

<!-- Languages with versions, key frameworks and libraries, database(s), infrastructure.
     One line per item, only load-bearing choices. Example:
     - Go 1.24 — services under services/*, chi router, pgx, zerolog
     - SvelteKit 2 — frontend under web/
     - PostgreSQL 17, Kafka (MSK), Terraform under infra/ -->

## Commands

<!-- The exact commands agents must use. These are the most load-bearing lines in the file. -->
- Build: `<command>`
- Test (all): `<command>`
- Test (single package/file): `<command>`
- E2E / integration suite: `<command>` <!-- or "none" — /feature runs this and needs to know -->
- Lint / format: `<command>`
- Run locally: `<command>`

## Layout

<!-- Only the non-obvious parts: where domains/services/entry points live, what is generated
     (and must not be hand-edited), where tests live relative to code. -->
- Design artifacts (`spec-*.md`, `brainstorm-*.md`): `<directory>` <!-- /spec, /brainstorm and /build use it; delete the line to keep them in the working directory -->

## Conventions

<!-- Rules an agent cannot infer from one file of the codebase. Examples:
     - Errors: wrap with eris, never fmt.Errorf; sentinel errors in <pkg>/errors.go
     - Tests: testcontainers over mocks for repositories; table-driven tests
     - API: breaking changes to public endpoints require a version bump
     - Commits: commitizen format, no AI attribution -->

## Boundaries

<!-- What agents must not do in this repo without explicit approval. Examples:
     - Never edit files under gen/ or *_gen.go — regenerate instead (`make generate`)
     - Never run migrations against anything but the local database
     - Secrets live in <system>; never hardcode or log them -->

## Verification

<!-- What "done" means here beyond tests passing: e.g. `make verify`, a smoke-test flow,
     required manual checks before a PR. -->
```
