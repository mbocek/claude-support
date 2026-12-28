# claude-support

A generic, stack-agnostic agent set plus the skills — typed as slash commands — that orchestrate it, for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

## Install

Run from your project root:

```bash
curl -fsSL https://raw.githubusercontent.com/mbocek/claude-support/main/install.sh | bash
```

This copies `agents/`, `scripts/` and each skill under `skills/` into `.claude/` (needs `curl`/`tar`). Then run `/bootstrap-project` to set up the `CLAUDE.md` the agents rely on.

Re-running replaces `.claude/agents/` wholesale and each shipped skill directory and script by name; your own skills, scripts and commands, and saved memories under `.claude/agent-memory/<agent>/`, are left untouched. Installs from before the move to skills are cleaned up: the nine old `.claude/commands/*.md` files and `.claude/templates/project-guide-template.md` are removed, since a leftover command would answer to the same `/name` as its skill.

From a clone, `bash /path/to/claude-support/install.sh` uses the checked-out files directly.

## Design

- **The skill does the work; agents are for what it cannot do itself.** `/poc` and `/feature` plan, implement, and verify inline. A subagent is dispatched only where a *separate* context genuinely beats the author's — reconnaissance too broad to hold, a review that must not be the author's own, or (in `/build`) bulk implementation on a cheaper model. That is why the agent set is small.
- **A review needs independence and a reviewer never weaker than the author.** A reviewer arrives with a clean context and an adversarial brief instead of the author's belief that the code is correct; on a weaker model it cannot judge the stronger author's work, so both reviewers run on Opus — above the Sonnet `implementer`, level with an Opus session. Under a Fable session the review earns its place through independence alone, and `/consult` is the stronger check. `/feature` therefore hard-wires `security-reviewer` to every change of a trust boundary rather than leaving it to self-assessment — and only to those, since a trigger that fires on any handling of input would put Opus on nearly every change.
- **Roles by phase, not by stack.** Stack specifics live in each project's `CLAUDE.md`, which Claude Code loads into every agent's context — so the same set works in any repo.
- **One repository or a directory of them.** Install into the directory you start Claude Code in. When that is a workspace holding several repositories, `scripts/git-context.sh` gives each skill the state of every repository with changes plus the rules for working there; plans, specs, reviews and commits then go per repository, with one base ref each. A `<repo>/CLAUDE.md` loads only once a file in that repository is opened, so the skills read it first and tell the agents they dispatch to do the same.
- **Design artifacts live where the project says.** `/spec` and `/brainstorm` write to the design-artifact directory named in `CLAUDE.md`, else to the working directory — in a workspace that is outside version control, so name one there.
- **The session sets the dial; only mechanical work overrides it.** `/model` and `/effort` stay the global cost dials: only `/commit` (Haiku, `low`) and `/build` (Sonnet, `medium` — it coordinates while the reviewers decide every fix) pin a model and an effort, so the level set for `/spec` does not follow the session into them. A skill's `model` holds for one turn only, so it suits single-turn skills; the saving is in output and thinking — on a long session the uncached switch can eat the input side, which is why `/spec` hands off through `/clear`. Agents pin the cheapest model that holds quality — Haiku for reconnaissance, Sonnet for implementing a spec, Opus for review and root-cause, Fable for escalation.
- **Skills are typed, not inferred.** A skill's `model` and `effort` apply only when the user runs it with `/name`; invoked by Claude itself, it would run on the session model. Every skill except `/commit` therefore sets `disable-model-invocation: true`, which also keeps its description out of every session's context. `/commit` stays invocable so that "commit this" in prose still follows the conventions — on the session model.
- **The pins assume the Anthropic API or a Claude subscription.** There the aliases [resolve](https://code.claude.com/docs/en/model-config#model-aliases) to Opus 5.6, Sonnet 5.6, Haiku 5.5 and Fable 5.2. On Bedrock, Google Cloud and Foundry `haiku` resolves to Haiku 4.5, which has no effort levels, so `scout` and `/commit` are weaker and dearer than this design expects — set `ANTHROPIC_DEFAULT_HAIKU_MODEL` there. `CLAUDE_CODE_EFFORT_LEVEL` overrides every `effort` pin in agents and skills alike; leave it unset.
- **A skill loads what the step needs, and scripts what a model would only approximate.** Templates — the spec, the brainstorm artifact, the consultant brief, the `CLAUDE.md` contract — sit next to their `SKILL.md` and are read at the step that writes them, not carried through a whole design dialogue. `/build` checks the frozen files with a bundled script rather than by comparing hashes in its head, and drops Write and Edit for its turn (`disallowed-tools`), so "the coordinator never writes code" does not rest on the prompt alone. `/spec` reads the session's effort and says so when it is too low for design.
- **Reading is delegated down.** Broad orientation in `/poc` and `/feature` goes to `scout` on Haiku: the files it sweeps never enter the session's context, which is re-sent on every later turn at the session model's price. The session reads only the files it edits.
- **Effort pinned only where quality must not follow the session**. `effort` in frontmatter overrides the session level, so every pin takes that agent off the `/effort` dial. The current models [default to `medium`](https://code.claude.com/docs/en/model-config#adjust-effort-level), so the reviewers pin `high`: a review that silently drops to `medium` is the cheapest place to lose quality. The debugger pins `high` too — the hard cases escalate to `/consult`, whose consultant pins `high` as well: on Fable 5.2 most of the gain arrives by `high`, and `xhigh` spends many more tokens for an uneven one; `implementer` pins `medium` — it executes a spec that already holds the thinking; `scout` pins `medium`, because at `low` Haiku 5.5 is more likely to skip a search or stop early, and a gap in its map costs far more on the session model than the extra Haiku tokens.
- **Design on the strong model, execute on the cheap one.** `/spec` settles every decision with the user and writes acceptance tests plus a spec that leaves nothing to judge; `/build` hands it to `implementer` on Sonnet and puts a strong-model review on both ends — the spec before handoff, the diff after. The cheap model never designs: anything the spec does not decide stops the build and goes back to `/spec`. Run `/spec` on Opus or Fable at `/effort high` or above — it is multi-turn, so a pin in the skill would not hold, and the default `medium` is too low for design.
- **Cost scales with the change.** `/poc` dispatches nothing but `scout`; `/feature` and `/debug` add reviewers only when the diff triggers them. The expensive agents' descriptions name the skills that dispatch them, so the session does not reach for Opus on its own after every edit or failing test.

Typical flow: `/brainstorm` → `/spec` → `/build` → `/commit` for larger work, `/feature` when one model doing it all is cheaper than a spec, `/poc` as a fast lane, and `/debug` / `/consult` as escalations.

## Agents

`effort` below is the frontmatter override — every agent pins one, so none follows the session's `/effort`.

| Agent | Model / effort | Access | Role |
|-------|----------------|--------|------|
| `scout` | haiku / medium | read-only | Fast reconnaissance — locates code, maps conventions |
| `implementer` | sonnet / medium | write | Executes a `/spec` literally; stops on anything the spec does not decide |
| `code-reviewer` | opus / high | read-only | Verification gate — correctness, concurrency, contracts |
| `security-reviewer` | opus / high | read-only | Adversarial review — injection, authN/Z, secrets, trust boundaries |
| `debugger` | opus / high | write | Root-cause analysis; fixes only on request |
| `fable-consultant` | fable / high | read-only | Escalation-only second opinion; invoked via `/consult`, opt-in from `/brainstorm` |

## Skills

Each is run by typing its name.

| Skill | Description |
|---------|-------------|
| `/brainstorm` | Sparring-partner ideation before the "what" is decided; runs inline (`scout` for ground truth, `fable-consultant` for a hard call) and ends in an artifact that feeds `/poc`, `/feature`, or `/spec` |
| `/spec` | Design with the user on the session model → acceptance tests → spec → independent review of the spec for executability. Accepts a `/brainstorm` artifact |
| `/build` | Coordinates on Sonnet (run it after `/clear`): runs a spec on `implementer`, verifies the acceptance criteria, Opus review against the spec (+ `security-reviewer` when a trust boundary changes), fix loop of at most 2 rounds — a criterion still red after the first goes to `debugger` |
| `/feature` | The disciplined lane, run inline on the session model: plan → **conditional approval gate** → implement → tests and e2e → review → fix loop → docs. Dispatches `scout` for broad orientation, `security-reviewer` (mandatory when a trust boundary changes) and `code-reviewer` (large or contract-changing diffs); otherwise reviews its own diff. Accepts a `/brainstorm` or `/poc` handoff |
| `/poc` | Fast lane to a minimal working prototype — built inline (`scout` only for broad recon), no tests, no review; hands off to `/feature` to harden |
| `/debug` | Structured debugging: reproduce → hypothesize → bisect → root cause; fix only on approval, `code-reviewer` only on large or contract-changing fixes |
| `/consult` | Escalation to `fable-consultant` with an enforced briefing protocol |
| `/bootstrap-project` | Audits or creates the project's `CLAUDE.md` from the contract template; also reports dead paths, contradicting rules, and in a workspace the repositories without a `CLAUDE.md` and the settings that never load |
| `/commit` | Git commit following [commitizen](https://commitizen-tools.github.io/commitizen/) conventions, with no AI attribution, unless `CLAUDE.md` says otherwise; one commit per repository in a workspace, approved together; runs on Haiku at `low` effort |

## Layout

```
agents/*.md            # 6 agents
skills/<name>/SKILL.md # 9 skills, each with the templates and scripts it uses
scripts/*.sh           # scripts several skills share
install.sh             # copies all three into .claude/ and removes the pre-skill install
```

`CLAUDE.md` is where each project supplies its stack, commands, conventions, and boundaries — see [`skills/bootstrap-project/project-guide-template.md`](skills/bootstrap-project/project-guide-template.md). Agents with `memory: project` persist durable findings through Claude Code's built-in agent memory. Enabling memory grants Write/Edit even for read-only roles, so read-only is enforced by the prompt.

## License

MIT
