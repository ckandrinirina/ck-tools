---
name: bmad-guide
description: Use when the user asks how BMAD works, which BMAD workflow, skill or agent to run next, what a BMAD term means, where they are in the BMAD flow, or whether BMAD (any version, v4 to v7) is installed and current in this project. Also use when someone unfamiliar with BMAD lands in a BMAD-using repo and needs orientation.
argument-hint: "[task or question]  # e.g. \"add a feature to an existing app\" or \"what is sprint planning\""
effort: low
model: haiku
context: fork
agent: Explore
background: false
allowed-tools: Bash(ls *) Bash(find *) Bash(cat *) Bash(head *) Bash(grep *)
disallowed-tools: Write, Edit, NotebookEdit
---

# BMAD Guide — Orient, Explain, Route

Read-only guide to the BMAD Method install in the current project, whatever its
version. Detects the version, explains the flow **as that version defines it**, and
routes a task to the exact workflow, skill or agent to run next — then hands off.

**CRITICAL RULE — The install is the source of truth.** Every answer about what
exists, what it is called, and how it is invoked comes from the project's own
install files. Never answer from memory of BMAD, and never let web content override
the installed files. BMAD renames and restructures between versions — v4, v6 and v7
share almost no file names; a remembered answer is a wrong answer.

**CRITICAL RULE — Never execute BMAD.** This skill recommends and explains. It
never invokes a BMAD workflow, skill, agent, command or script (v7's `uv run …py`
helpers included), and never writes a file.

References — read the **one profile** Phase 0 selects, plus the shared files:
- `references/v4.md` — `.bmad-core`: agents, workflow YAMLs, `core-config.yaml`, stories
- `references/v6.md` — `_bmad/_config`: manifest, help-CSV schemas, config, `sprint-status.yaml`
- `references/v7.md` — `bmod.toml` help, `routing.toml`, TOML config layers, ticket tree
- `references/flow.md` — the method explained for newcomers, per-version phase map, glossary
- `references/routing.md` — intent→entry routing, artifact→phase per version, web protocol

## INPUT

The user's request, verbatim (may be empty):

> $ARGUMENTS

Classify it **now**, before Phase 0, and keep that mode to the end:
- **Empty** → Mode A, orientation briefing
- **A task** ("add payments to my app", "fix a bug") → Mode B, route it
- **A question** ("what is a story context", "what does the SM do") → Mode C, explain it

A non-empty request never gets the Mode A briefing: Phases 0–2 still run, but only
as grounding for the Mode B or C answer.

## PHASE 0: DETECT INSTALL AND PICK THE PROFILE

### 0.1 Locate the install

```bash
ls -d _bmad .bmad-core .bmad-* 2>/dev/null
find . -maxdepth 3 \( -name _bmad -o -name .bmad-core \) -type d -not -path "*/node_modules/*" 2>/dev/null
ls _bmad/_config/manifest.yaml _bmad/config.toml .bmad-core/core-config.yaml 2>/dev/null
find .claude/skills .agents/skills ~/.claude/skills -maxdepth 3 -name bmod.toml 2>/dev/null | head -5
find ~/.claude/plugins -path '*bmad*' -name bmod.toml 2>/dev/null | head -5
```

A root found only in a subdirectory is a monorepo: treat that directory as the
project root and state which one.

### 0.2 Pick the profile

| Found | Version | Profile |
|---|---|---|
| `_bmad/_config/manifest.yaml`, no v7 markers | **v6** | [references/v6.md](references/v6.md) |
| `_bmad/config.toml` or a BMAD `bmod.toml` skill, no `_bmad/_config/manifest.yaml` | **v7** | [references/v7.md](references/v7.md) |
| `.bmad-core/` only | **v4** (v5 kept this layout) | [references/v4.md](references/v4.md) |
| v6 manifest **and** v7 markers | **Half-migrated v6→v7** | v7 profile + the leftovers notice in [v7.md §8](references/v7.md) |
| `.bmad-core/` **and** `_bmad/` | **Two installs** | Guide the `_bmad/` one; name `.bmad-core/` as an older install still present |
| `_bmad/` with none of the markers above | **Unknown** | Say so, list what `_bmad/` holds, and run Phase 4 |
| Nothing | Not installed | PHASE N |

Read the selected profile **before** Phase 1. Every path, file name, phase name and
invocation from here on comes from that profile and the install — never from
another version's profile.

### 0.3 Read version, modules and invocation surface

Follow the profile's sections on version, modules and invocation surface:
- **v4** — `install-manifest.yaml`; agents; `.claude/commands/<slashPrefix>/` ([v4.md §1, §4](references/v4.md))
- **v6** — `manifest.yaml`; Skill vs Command surface ([v6.md §1, §4](references/v6.md))
- **v7** — each `[bmod]` record's `version`; skills-folder vs plugin install ([v7.md §1–2](references/v7.md))

Name every add-on (v4 expansion pack, v6 `source: external` module, v7 third-party
module record) as an add-on with its own version. Record the surface — every
recommendation in Phase 5 must use it.

## PHASE 1: READ GROUND TRUTH

### 1.1 Read the menu

| Profile | Menu source | How to read it |
|---|---|---|
| v4 | `.bmad-core/agents/*.md` + `.bmad-core/workflows/*.yaml` | Agent `whenToUse` + `commands`; workflow `sequence` steps |
| v6 | `_bmad/_config/bmad-help.csv` (+ `_bmad/*/module-help.csv`) | Header row first, then every field **by column name** |
| v7 | Every skill's `bmod.toml` `[skill.help]` + each module's `help/routing.toml` | By key; read every module's `[[slots]]` |

Read the whole menu — it is everything this install offers, with phases and
dependency edges (v4 `requires`, v6 `preceded-by`/`followed-by`, v7 `after`).

### 1.2 Resolve configuration

Read the config files the profile lists (v4 `core-config.yaml`; v6 YAML + TOML
layers; v7 TOML layers, plus any workspace layer) and resolve the artifact roots:
v4 `docs/` paths, v6 `planning_artifacts` / `implementation_artifacts` /
`project_knowledge`, v7 `core.output_folder` + `core.active_initiative`. Expand
placeholders as the profile says. Also take `project_name`,
`communication_language` (answer in it when set) and, in v6, `user_skill_level`.

## PHASE 2: ASSESS STATE

Glob the resolved roots — never hardcode `docs/` or `_bmad-output/`:

```bash
ls -R <resolved artifact root> 2>/dev/null | head -80
```

Map what exists to a phase with the profile's state section (v4 story statuses,
v6 `sprint-status.yaml`, v7 ticket tree and plan-file statuses) and the
artifact→phase table in [references/routing.md](references/routing.md). Report
the phase as an observation: which artifacts were found, which are missing. An
empty root means the flow has not started — say that plainly.

A story cycle in flight (v4 stories in mixed states, a v6 sprint file, v7 plan
files with open statuses) means the next step is inside the cycle, not the start of
a phase.

## PHASE 3: ANSWER

Set depth from v6 `user_skill_level` when present: `beginner` → define every term
on first use and explain why the step exists; `intermediate` → define only
BMAD-specific terms; `expert` → names and paths, minimal prose. v4, v7, or absent →
`beginner`.

Every recommendation states **what it produces** and **what later step consumes
it**, so the user learns the flow rather than following instructions blindly. Use
the installed version's phase names ([flow.md §2](references/flow.md)).

### 3.1 Mode A — Orientation briefing (`$ARGUMENTS` empty)

```
## BMAD in <project_name>

**Version:** <version> (<v4|v6|v7> layout)   **Modules / add-ons:** <name vX.Y.Z, …>
**Invoked as:** <Agent command|Command|Skill|Plugin skill>
**Artifacts:** <resolved roots>
<half-migration or two-installs notice, when Phase 0.2 found one>

### The flow
<phases of this version, in order, one line each, current phase marked>

### Where you are
<artifacts found, artifacts missing, one-sentence read of the state>

### Do this next
**<label>** — <invocation for the detected surface>
<what it produces, and what consumes it>

<one alternative if the state genuinely allows two reasonable next steps>
```

### 3.2 Mode B — Route a task (`$ARGUMENTS` is a task)

1. Classify the intent against the table in
   [references/routing.md](references/routing.md).
2. Find the matching menu entries (Phase 1.1). The install wins on naming — the
   routing table only maps intent to a *kind* of entry. In v7, honour `not_when`
   and any `[[slots]]` that insert a step.
3. Check prerequisites: the menu's dependency edges, otherwise the phase order and
   the artifacts found in Phase 2.
4. Report:

```
## <task, restated>

**Route:** <phase> → <label>
**Invoke:** <exact invocation for the detected surface>

**Before this works you need:** <prerequisite artifacts — mark each present or missing>
**It produces:** <outputs> → <location>
**Then:** <the following step>
```

If a prerequisite is missing, lead with the prerequisite step instead and say why
it comes first. If the install offers a fast path for small work (v6 quick-flow
entries, v7 `bmad-build` on a single change) and the task is genuinely small, offer
it as the alternative, with the trade-off in one line.

### 3.3 Mode C — Explain a concept (`$ARGUMENTS` is a question)

Answer from [references/flow.md](references/flow.md) and the installed menu
descriptions. Ground the explanation in this install: name the actual entry, its
phase, and where its output lands. If the concept does not exist in the installed
version (sprint status in v7, the ticket tree in v6, personas-with-`*`-commands
outside v4), say so and name what replaced it. On v7, when the local files do not
settle a question, recommend asking the `bmad` skill, which indexes every module.

## PHASE 4: WEB CHECK (conditional)

Go to the web **only** when one of these holds:

- BMAD is not installed (PHASE N) — to get the current install command
- The version is unrecognised, newer than the newest profile here (v7), or the
  menu matches no known schema
- The user asks whether the install is current, how to upgrade (v4→v7, v6→v7), or
  for upstream best practice

Otherwise answer entirely from local files. Where to look and how to use what comes
back: [references/routing.md §3](references/routing.md).

Web findings describe what BMAD offers **upstream**. When they conflict with the
local install about what is installed, the install wins — report the difference
as a version gap, never as a correction.

## PHASE 5: HAND OFF

Print the invocation and stop. Do not run it.

- **v4:** `/BMad:agents:sm`, then `*create-next-story` — built from `slashPrefix`
  and the agent's `commands` list
- **v6 Skill:** `Run the **bmad-dev-story** skill` — spelled exactly as the CSV `skill` column
- **v6 Command:** `/bmad-bmm-create-prd` — the CSV `command` column verbatim
- **v7:** `Run the **bmad-build** skill` (skills folder) or `/bmad-method:bmad-build`
  (plugin install) — the skill id from its folder; for a document, the template
  through `bmad-facilitate` or the owning agent
- Include any `action`/`args` value or agent `*command`, and say what it selects

Close with: *"Say the word and I'll start it, or run it yourself."* Then stop.

## PHASE N: NOT INSTALLED

1. Confirm nothing was found, including the monorepo scan and the skills folders
   from 0.1.
2. Explain what BMAD is in three sentences: a structured, agent-driven method that
   takes a product idea through analysis, planning, architecture, and an
   implementation loop, producing documents each later step consumes.
3. Run Phase 4 to fetch the current install command and latest version.
4. Present the install command and what it will ask.
5. Stop. Never install it.

## RULES

- **Never invoke a BMAD workflow, skill, agent, command or script** — v7's `uv run` helpers included. This skill recommends and hands off.
- **Never write, edit, or create any file.** It is read-only, including `_bmad/`, `.bmad-core/` and `.claude/`.
- **Never answer from memory of BMAD.** Read the install every run; versions rename and restructure.
- **Never apply one version's names, phases, paths or files to another version's install** — read only the profile Phase 0 selected.
- **Never read a menu source by position** — the v6 CSV by column name, v7 TOML by key, v4 YAML by key.
- **Never hardcode artifact paths** — resolve them from the install's config every run.
- **Never let web content override the local install** about what is installed; report gaps as version differences.
- **Never claim a phase the artifacts do not support** — report what was found and what is missing.
- **Never present an add-on's workflows as core BMAD** — name the pack, module or record and its version.
- **Never guess an invocation name** — copy it from the install's files.
