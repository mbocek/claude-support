---
allowed-tools: Bash(git:*), Bash(bash *scripts/git-context.sh), Bash(echo:*), Read, Grep, Glob, Agent, SendMessage, AskUserQuestion
description: Structured debugging — reproduce → hypothesize → bisect → root cause → optional fix
disable-model-invocation: true
---

## Context

- Arguments (bug description / symptom): $ARGUMENTS

!`bash ${CLAUDE_SKILL_DIR}/../../scripts/git-context.sh`

## Your task

Drive a disciplined debugging session using the **debugger** agent. The command exists to enforce order: reproduce before theorizing, diagnose before fixing.

If `$ARGUMENTS` is empty, ask the user for: the observed behavior, the expected behavior, when it started (if known), and how to trigger it (if known).

### Step 1 — Collect the evidence

Gather what exists before dispatching: error output, failing test names, logs, the suspected timeframe ("started after Friday's deploy" → candidate commit range from `git log`). Ask the user for artifacts they mentioned but didn't paste. Evidence collected here saves the expensive agent's tokens.

### Step 2 — Dispatch the debugger (diagnosis only)

Dispatch **debugger** with the symptom, evidence, and repo pointers; it brings its own method. In a multi-repo workspace name every repository on the failing path, not just the one that shows the symptom, and tell it to read each `<repo>/CLAUDE.md`, which its context does not hold. Ask for the diagnosis and the ruled-out list only, no fix yet. If it cannot reproduce the bug, it should return with the evidence it still needs rather than a theory.

### Step 3 — Present the diagnosis

Relay to the user: root cause, evidence chain, reproduction, and what was ruled out. **Stop here if the user only asked "why"** — the diagnosis is the deliverable; don't apply a fix until they ask for one.

### Step 4 — Fix (on approval)

When the user wants the fix, continue the **same debugger** instance (SendMessage to its ID or name) — a fresh dispatch starts with an empty context and would re-derive the whole diagnosis. If the tool cannot resume a subagent, dispatch a new one with the full diagnosis in the prompt. Ask it to apply the minimal change that removes the cause plus the regression test that would have caught the bug, and to clean up all temporary instrumentation. Then review the fix: dispatch **code-reviewer** when it spans several modules, changes a public contract or schema, or involves concurrency, migrations, or caching — bug fixes written under pressure are prime regression material. Otherwise read the fix diff yourself against the diagnosis, hunting for what it breaks rather than confirming it looks fine.

### Escalation

If two genuinely different diagnosis rounds fail to produce a confirmed root cause, suggest `/consult` — the failed attempts and collected evidence are exactly the briefing it needs.
