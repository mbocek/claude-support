---
allowed-tools: Bash(git:*), Bash(bash *scripts/git-context.sh), Bash(cat:*), Bash(echo:*), Read, AskUserQuestion
description: Create a git commit following project conventions
when_to_use: The user asks to commit, save, or check in the current changes — "commit this", "commitni to", "udělej commit".
model: haiku
effort: low
---

## Context

!`bash ${CLAUDE_SKILL_DIR}/../../scripts/git-context.sh`

## Commit conventions

The project's `CLAUDE.md` wins wherever it says something else about commits: message format, markers, a changelog entry. These are the defaults:

- **Format**: commitizen — `<type>(<scope>): <description>`
- **Types**: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `ci`, `perf`, `style`
- **Scope**: the module or bounded context affected — reuse the scopes this repo's recent commits already use
- **Description**: lowercase, imperative mood, no period at end
- **No AI attribution**: never add Co-Authored-By or any AI/Claude mentions
- **Atomic**: each commit should represent one complete, working change
- **Do NOT commit**: `.env`, credentials, secrets, large binaries, or `node_modules`

## Your task

Commit the changes above. If there are none, or this is not a git repository, say so and stop.

1. In a multi-repo workspace, take the repositories the user named or the ones this session changed; if neither settles it, ask. Read `<repo>/CLAUDE.md` of each for its commit rules.
2. Read the diff of the files that matter (`git diff [--cached] -- <path>`) to determine the correct type and scope — the status above is only the index
3. Decide the commits: one by default, one per repository in a workspace, and more only when the changes are clearly unrelated. If something is already staged, that is the user's choice of what to commit: leave the rest alone
4. Write a concise message for each (1-2 lines) that focuses on the "why" not the "what"
5. **Show the user every proposed commit** — repository, files, message — and ask once with AskUserQuestion whether to proceed, edit, or cancel — a typed reply would end this turn and drop the Haiku pin
6. Wait for user confirmation — only then stage the relevant files by path and create the commits. If a hook rejects one, follow what it asks when that needs no change to the approved commit beyond a marker in the message; otherwise report it and stop. Never bypass a hook

Use a HEREDOC for the commit message to preserve formatting:
```
git commit -m "$(cat <<'EOF'
<type>(<scope>): <description>

<optional body — only if the change is non-obvious>
EOF
)"
```

Do not push. Do not use any other tools besides git commands, Read for `CLAUDE.md`, and AskUserQuestion.
