# The BMAD Flow — Explained for Newcomers

Teaching material for Phase 3. The **shape** of the method is stable from v4 to
v7; the **names** are not. Always take names, phases, and invocations from the
installed files (through the selected profile), and use this file for the *why*.

## 1. The one-paragraph version

BMAD turns "I have an idea" into shipped code by making each step produce a
written document that the next step consumes. Instead of one long conversation
where context is lost, you get a chain: a brief feeds a requirements document,
which feeds an architecture, which feeds epics and stories, which feed a
story-by-story build loop. Each step is run by a specialist role with a narrow
job. The documents are the memory — that is the whole trick.

## 2. The phases

Every version walks the same four stages; each names them differently. Use the
installed version's column when you talk to the user.

| Stage — question it answers | v4 (agent hand-off) | v6 (`phase` column) | v7 (`[skill.help] phase`) | Typical outputs |
|---|---|---|---|---|
| Is this idea worth building, and what is it? | analyst | `1-analysis` | `analyze` | brainstorm, research, product brief |
| What exactly are we building? | pm, ux-expert | `2-planning` | `plan` | PRD, UX design |
| How will it be built, and in what pieces? | architect, po (validate, shard) | `3-solutioning` | `plan` | architecture, epics and stories, readiness check |
| Build it, one story at a time | sm → dev → qa | `4-implementation` | `implement`, `validate` | stories, code, reviews, retrospective |
| Cross-cutting work | bmad-master, bmad-orchestrator | `anytime` | `anytime` | documentation, project context, course correction, quick paths |

v6 phase labels moved within the line: 6.0–6.10 used the numbered ids above (6.0
also had `0-learning`); 6.12 relabels them `plan` (brief, architecture, epics,
sprint planning), `2-planning` (PRD, UX), `ship` (build, review, tests,
retrospective) and `anytime`. Always show the labels the installed CSV uses. v7 folds
architecture into `plan` and slices work into a ticket tree instead of epics files.

**`anytime` entries are not a phase you pass through.** They are tools you reach
for when needed — documenting an existing codebase, correcting course when
requirements change, or taking a fast path for small work.

### Why the order matters

Each phase's output is the next phase's input. Skipping ahead is the single most
common failure: architecture without requirements produces a design for the wrong
product, and stories without architecture produce parts that do not fit together.
When routing, always name the missing prerequisite rather than the desired step.

## 3. The story cycle

Implementation is a loop, not a list. The v6 shape:

```
sprint planning  ──▶  create story  ──▶  validate story  ──▶  dev story
                            ▲                                     │
                            │                                     ▼
                    (next story)  ◀──  code review  ──▶  (fixes: back to dev story)
                            │
                     (epic done)  ──▶  retrospective
```

Read the actual edges from the CSV when it has `preceded-by` / `followed-by`;
derive them from `phase` + `sequence` otherwise.

- **v4** — `sm` drafts the next story → `po` may validate → `dev` implements →
  `qa` reviews → next story. Position comes from the story files' `Status`.
- **v7** — Sofia (`bmad-agent-po`) refines the next ready entry into a Refined
  Story → `bmad-build` plans, builds, reviews and commits (ends at `built`) →
  `bmad-code-review` if wanted → a human marks `done` → `bmad-retrospective` at
  epic end. Position comes from the plan files' `status`.

The loop is why "where am I?" is answerable: the version's state files (v4
stories, v6 sprint-status, v7 plan files) pinpoint the position exactly.

## 4. Roles

v4 is all agents (personas with `*` commands); v6.0 attaches a named agent to
each entry (`agent-name`, `agent-display-name`); v6.10 folds most work into skills;
v7 has six named Method agents (Mary, John, Sofia, Sally, Winston, Amelia) beside
direct skills. Both express the same idea: **one narrow role per step, so
the model is not asked to be product manager and developer in the same breath.**

Commonly seen roles: analyst (research, briefs), product manager (requirements),
UX designer, architect (technical design), scrum master (stories, sprints),
developer (implementation), QA / test architect (test strategy and automation),
tech writer (documentation).

Read the roles this install actually has — v4 `.bmad-core/agents/`, v6
`agent-manifest.csv` or the `agent-name` column, v7 `bmad-agent-*` skills and
`[skill.help] persona`. Never present a role the install does not have.

## 5. Artifacts and where they live

Resolve the roots from config every run — never hardcode:

- **v4** — `core-config.yaml` paths, by default all under `docs/`: `prd.md`,
  `architecture.md` (or their sharded folders), `stories/`, `qa/`
- **v6** — `planning_artifacts` (briefs, PRD, UX, architecture, epics, readiness),
  `implementation_artifacts` (sprint status, stories, retrospectives) and
  `project_knowledge` (codebase docs, project context), usually under `_bmad-output/`
- **v7** — one `core.output_folder` (default `_bmad-output/`) holding the ticket
  tree: program / initiative / epic containers, their `prd-*`, `ux-*`, `arch-*` run
  folders, and `tickets/` with stories and plans. Project context is `AGENTS.md`.

## 6. Scale

BMAD is meant to run at different weights: a one-line fix should not require a
PRD. Versions express this differently — some through explicit project levels,
some through fast-path workflows whose descriptions say they skip extensive
planning, some through workflows that scale their own output.

**Do not assert a specific level taxonomy.** Read how this install expresses
scale: look for entries whose description mentions quick, one-off, or small
changes, and offer them as the light path. If the install has explicit levels,
the CSV descriptions will say so.

## 7. Greenfield vs brownfield

- **Greenfield** — new project. Start at the first stage and walk forward (v4: the
  `greenfield-*` workflow).
- **Brownfield** — existing codebase. Run the codebase-documentation and
  project-context entries *first* (v4: the `brownfield-*` workflow; v6:
  `anytime`; v7: `bmad-project-context`, `bmad-deep-recon` on the repo), so later phases plan against
  what actually exists rather than an imagined system. Architecture in brownfield
  ratifies the current design instead of inventing one.

Detect which case applies from the repo itself: substantial source code with no
planning artifacts means brownfield, and the first recommendation should be to
generate project context.

## 8. Glossary

| Term | Meaning |
|---|---|
| **Workflow** | One runnable unit of the method — produces a defined output (v4: a `workflows/*.yaml` end-to-end flow) |
| **Skill / command** | How a workflow is invoked; which one depends on the version |
| **Agent command** | v4 only: a `*command` typed inside a loaded agent persona |
| **Module** | A bundle of workflows. v6: `core`, `bmm`, external add-ons. v7: `core-tools`, `method`, others, each a `bmod-<code>` record. v4: expansion packs |
| **Ticket tree** | v7 only: program → initiative → epic containers with `tickets/tickets.toml` |
| **Initiative / active initiative** | v7 only: a product effort container; the one `core.active_initiative` points at |
| **Refined Story** | v7 only: a story leaf file with full acceptance criteria, `refined: true` once approved |
| **Slot** | v7 only: a module inserting its step into another module's flow (`[[slots]]`) |
| **Menu code** | Two-or-three letter shortcut for an entry (`PRD`, `CS`, `DS`) |
| **PRD** | Product Requirements Document — the authoritative "what we are building" |
| **Epic** | A group of related stories delivering one meaningful capability |
| **Story** | One unit of implementable work with acceptance criteria |
| **Story context / project context** | A compact, LLM-oriented file of rules and patterns so the build agent follows house conventions |
| **Sharding** | Splitting a document that has grown too large into linked pieces |
| **Sprint status** | v6 only: `sprint-status.yaml`, the tracker recording each story's state (v4 reads story files; v7 reads plan files) |
| **Readiness check** | Verification that requirements, design, and stories agree before building |
| **Correct course** | The workflow for when reality diverges from the plan |
| **Party mode** | Multiple agent personas discussing one problem together |
| **Elicitation** | Structured techniques that push the model to critique and improve its own output |
| **Retrospective** | End-of-epic review feeding lessons into the next epic |

## 9. Depth by skill level

`user_skill_level` from v6 `bmm/config.yaml` (v4 and v7 have none — use `beginner`):

- **`beginner`** — define each term on first use; state why the step exists and
  what breaks if it is skipped; recommend exactly one next step
- **`intermediate`** — define BMAD-specific terms only; name prerequisites; one
  recommendation plus at most one alternative
- **`expert`** — names, phases, paths, invocation. No explanation unless asked

Absent value → treat as `beginner`. A user asking this guide for help is, by
definition, not yet oriented.
