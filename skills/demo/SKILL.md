---
name: demo
description: Use when the user wants a demo video of their app, every feature shown in one recorded walkthrough, or wants the app tried like a real user to find what does not work. Reads a ck-code, ck-code-lite or ck-oneshot plan when the project has one.
argument-hint: "[feature, epic or task…] [--url <http://localhost:3000>] [--list | --clean]"
effort: medium
allowed-tools: Bash(ck-demo*) Bash(${CLAUDE_PLUGIN_ROOT}/bin/ck-demo*) Bash(git rev-parse*) Bash(ls*) Bash(curl -s*) Read Write Edit Glob Grep AskUserQuestion
---

# Demo — Record Every Feature, Report What Is Broken

Plays the app in a headless browser the way a person uses it — a pointer that moves and
clicks, keys typed one by one, a caption for each step — and records it as one video with a
chapter per feature. A step fails where a person would be stuck: the button is not there, is
disabled, sits under something else, or the result never shows. The video and its report land
in `_ck-demo/<run>/`, which is never committed, and the run always ends by asking whether to
keep it.

All recording goes through `ck-demo` (not on `PATH` → `"${CLAUDE_PLUGIN_ROOT}/bin/ck-demo"`).

- [references/sources.md](references/sources.md) — where the features and the start command
  live in a ck-code, ck-code-lite or ck-oneshot project, or in a repo with none. Read in Phase 1.
- [references/scenario.md](references/scenario.md) — the scenario file and every step. Read in Phase 3.

## INPUT

`$ARGUMENTS` — optional names of the features, epics or tasks to cover (default: every finished
one), `--url <base URL>` when the app already runs, `--list` (show kept demos and stop) or
`--clean` (Phase 0 only, then stop).

## PHASE 0: OLD DEMOS FIRST

```bash
ck-demo list
```

Nothing printed → go on. Otherwise show the rows (folder, size, age, result) and ask **one**
`AskUserQuestion` (`multiSelect: true`): which of them to delete, with "Keep all" as an option.
Delete the picked ones with `ck-demo clean <dir>…` and say what was freed. Ask this on every
run: a kept video is asked about again the next time, so none stays for ever unnoticed.
`--list` → stop after the rows. `--clean` → stop after the deletion.

## PHASE 1: THE FEATURES

`Read` [references/sources.md](references/sources.md), detect which workflow the project uses,
and list the finished features from its own plan: the name a user would give it, and its
acceptance criteria. Work not finished yet is left out and named as such. No plan → the
features come from the README and the app's routes.

Show the list, grouped, with the count, and go on without asking when it is 12 features or
fewer. More than 12 → ask once which group to record first; a demo over about five minutes is
not watched.

## PHASE 2: THE RUNNING APP

1. `--url` given, or the start command's address already answers (`curl -s -o /dev/null -w '%{http_code}' <url>`) → use it.
2. Otherwise start the app with the project's own start command (sources.md), in the
   background, and wait until the address answers. Never install, migrate or seed on your own
   beyond what that command does.
3. An app with no page a browser can open (a CLI, a library, a native-only mobile or desktop
   app with no web build) → say that `ck-demo` records browser apps only, name the manual
   alternative (`/ck-code:verify` in a ck-code project), and stop.

The base URL must be local — `localhost`, `127.0.0.1`, `*.localhost`, `*.test` — or a staging
host the user named in this conversation. Never record against production.

## PHASE 3: THE SCENARIO

`Read` [references/scenario.md](references/scenario.md). For each feature, read the code of its
screen (the route, the component, the form) and write its steps from what is really there: the
visible button text, the field labels, the text that proves the result. One feature = one
chapter, each ending on an `expect…` step taken from its acceptance criteria.

- Sign-in → the project's seed or test account (seed files, `.env.example`, fixtures, the
  README). None → ask the user once for a test account; never a real password.
- Data typed into forms is plainly fake (`Demo User`, `demo@example.test`).
- A step that deletes real data, sends a message or pays is left out unless the project is
  plainly in a test mode; say which were left out.

Write it to `_ck-demo/<YYYY-MM-DD-HHMM>/scenario.json`.

## PHASE 4: RECORD

```bash
ck-demo run _ck-demo/2026-12-09-1430/scenario.json --out _ck-demo/2026-12-09-1430
```

Run it in the background when the scenario has more than about 8 features. It prints one line
per feature: `PASS`, `WARN` (works, but a JavaScript error or a 5xx answer was seen) or `FAIL`
with the step and the reason.

For every `FAIL`, `Read` its screenshot and decide which it is:

- **The scenario was wrong** — the screen shows the control under another name, or the step
  order was off. Fix the scenario from what the screenshot and the code show and record again.
  Two re-records at most.
- **The app is wrong** — the control is missing, dead, disabled, covered, or the result never
  comes. Leave the step as it is: the red caption in the video is the finding.

Never drop or loosen an `expect…` step to turn a `FAIL` into a `PASS`.

## PHASE 5: REPORT

Lead with one line (`9 of 11 features work — 2 are broken, 1 shows errors`), then a table:
feature · result · what a user sees when it fails. Then the video's path, length and size.

For each broken feature give the command that takes it on, and do not fix anything here:

| Project | Command |
|---|---|
| ck-code | `/ck-code:fix <story path> --report "<what the demo showed>"` |
| ck-code-lite, or after a ck-oneshot hand-over | `/ck-code-lite:start "<bug in one line>"` |
| a ck-oneshot run still open | `/ck-oneshot:issues "<bug in one line>"` |
| anything else | `/ck-tools:implement "<bug in one line>"` |

Stop the app if this run started it, and the services it brought up (`docker compose stop`, never
`down`: the project's data stays).

## PHASE 6: KEEP OR DELETE — always asked

Ask with `AskUserQuestion`, after the user has the path and can open the video:

- **Keep it** — stays in `_ck-demo/`; the next run asks again, and `/ck-tools:disk-clean`
  lists it as `demo-videos`.
- **Delete the video, keep the report** — remove `demo.mp4` and `failures/`, keep
  `report.json` and `scenario.json` (a few KB), so the same demo can be recorded again.
- **Delete everything** — `ck-demo clean <run folder>`.

Say what was freed. A user who wants the video elsewhere copies it out first; say so when they
hesitate.

## RULES

- **Never record against production**, and never type a real password — a seed or test account, or one the user gives for this app.
- **Never loosen or remove an expectation to make a feature pass** — a failing step is the result the user asked for.
- **Never fix a broken feature in this skill** — report it with the command that takes it on.
- **Never end a run without the keep-or-delete question** (Phase 6), and never skip the old-demos question (Phase 0) when `ck-demo list` prints a row.
- **Never write a video outside `_ck-demo/`**, and never commit that folder — `ck-demo` writes its `.gitignore`.
- **Never write a step from a guess** — every selector comes from the screen's code or a screenshot of it.
- **Never keep the app running** after a run that started it.
