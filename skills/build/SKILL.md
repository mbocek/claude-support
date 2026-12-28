---
allowed-tools: Bash, Read, Grep, Glob, Agent, SendMessage, AskUserQuestion
argument-hint: spec-*.md
description: Execute a /spec on the cheaper implementer, with strong-model review and a fix loop
model: sonnet
effort: medium
disable-model-invocation: true
disallowed-tools: Write, Edit, NotebookEdit
---

## Context

- Arguments (spec file): $ARGUMENTS
- Specs here, newest first: !`ls -1t spec-*.md 2>/dev/null || echo "(none)"`

!`bash ${CLAUDE_SKILL_DIR}/../../scripts/git-context.sh`

## Your task

You coordinate; you neither write code nor design fixes. `implementer` writes the code, the reviewers (Opus) judge it and decide every fix, and the spec is the contract between them. Keep your own context small: pass paths and refs, never paste files or diffs.

If `$ARGUMENTS` does not name a spec, pick the newest `spec-*.md` — listed above, or anywhere under the design-artifact directory when `CLAUDE.md` names one — and say which one; if there is none, tell the user to run `/spec` first.

### 1. Implement

The HEAD above is the base ref. In a multi-repo workspace there is one per repository the spec's steps name: take each with `git -C <repo> rev-parse --short HEAD`, and wherever this skill says "the base ref", pass every agent the full list as `<repo>: <base ref>` lines and tell it to run git as `git -C <repo>` and to read each `<repo>/CLAUDE.md`, which its context does not hold. If the working tree holds anything besides the spec and its frozen test files, say so in one line. The frozen files are untracked, so `git diff` cannot show edits to them: run `bash ${CLAUDE_SKILL_DIR}/frozen-files.sh snapshot <spec>` before dispatching and `bash ${CLAUDE_SKILL_DIR}/frozen-files.sh verify <spec>` after every implementer round — a file it reports as changed is a finding. Run both from the directory this session started in; the spec's paths are relative to it. Dispatch **implementer** with the spec path and the base ref.

If it returns **blocked**, the spec did not decide something. Do not resolve it here and do not re-dispatch with your own decision: report the blocker verbatim and tell the user to amend the spec with `/spec`. Stop.

### 2. Verify

Run the spec's acceptance criteria yourself — green means observed green. Send long output to a file and read only the failures. If anything is red, go to step 4 with the failures as the findings.

If the change touches anything a user sees, look at it — nobody else in this pipeline does, and a green build with a clean review says nothing about the screen. Run the app the way the project's `CLAUDE.md` says, drive each changed screen as a user would (open it, switch between records, save, reopen), screenshot it, and read the screenshot next to the reference screen the spec names. Spacing, width, alignment, a control styled unlike its neighbours, or a click that has to be repeated is a finding exactly like a failing test. Re-take the screenshots after every fix round.

### 3. Review

Dispatch **code-reviewer**: the spec path, the base ref, the changed-file list from `git status --short` in every touched repository (it runs `git diff` itself, which misses untracked new files), and the spec's Review focus. Ask it to check the change against the spec — every step done as specified, nothing out of scope, frozen files untouched — besides its usual review. Ask both reviewers to give, for each finding above nit level, a concrete fix instruction the implementer can carry out literally (files, what changes), not just a direction. If the spec lists a sensitive surface or the changed files add or alter a trust boundary (a new entry point for external input; changed authN/Z or validation; secrets; payment logic; a query, command, path, or outbound request built from external input; deserialization of external data), dispatch **security-reviewer** in the same message so both run in parallel.

### 4. Fix loop

Relay the reviewers' fix instructions for each finding above nit level unchanged; when one gives only a direction, ask that reviewer (SendMessage) for the concrete fix — never design it here, and the implementer must not choose one either. For a red acceptance criterion or a visual finding, the failure output or the screenshot diff against the reference screen is the instruction — for the first round only. A criterion still red after a fix round is not the implementer's to guess at twice: dispatch **debugger** for a diagnosis only (failure output, spec path, base ref; no fix, working tree left as found) and relay its root cause and fix instruction. Send them to the **same implementer** (SendMessage to its ID or name) with the base ref; if the tool cannot resume a subagent, dispatch a new one with the spec path and the findings. Then re-run the criteria and re-dispatch only the reviewer that raised them as a **delta review**: its own findings verbatim and the ref the fixes start from; it confirms each is resolved and checks the fixes, nothing more.

A finding that shows the spec itself is wrong is not fixed in code: stop and send it to the user for `/spec`. Cap the loop at 2 rounds; findings that survive go into the summary as open.

### 5. Report

One short summary: what was built, the acceptance criteria with real results, the screenshots you checked (paths), the reviewers that ran and their verdicts, files changed, and **Open** — surviving findings, deviations, anything unverified. Do not commit — suggest `/commit`.
