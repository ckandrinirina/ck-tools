# Changelog

All notable changes to ck-tools are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [3.7.1] — 2026-12-22

### Changed
- **native-commands**: refreshed for Claude Code 2.1.354 and Opus/Sonnet 5.6 — `/fast` on Opus 5.6, effort starting at medium on the 5.6 models (Shift+Up/Down), `/goal` up to 8,000 characters, and `/code-review`'s `--stack`, `--include-nits`/`--include-pre-existing` and finding labels.
- **status line tests**: cover the 5.6 model ids.

## [3.7.0] — 2026-12-17 (LTS)

Long-term-support release: the skills rewritten for current Claude models. No behaviour change.

### Changed
- **all skills and agents**: each RULES block is one line per rule, pointing to the phase that states it; incident histories became one-clause reasons; and CRITICAL, HARD GATE, STOP and bold-caps emphasis became plain imperatives, which current models follow without over-reacting. Every rule, gate, command, heading, link and output format is unchanged (skills + agents 185.3 → 181.4 KB).

## [3.6.2] — 2026-12-14

### Fixed
- **disk-clean**: `docker-anon` removed every anonymous volume no container used, so a local dev database whose container was gone (Postgres and other database images keep their data in an anonymous volume when the compose file names none) was deleted as a leftover. `ck-disk` now looks inside each volume first; one holding Postgres, MySQL/MariaDB, MongoDB, Redis, SQLite, Elasticsearch, CouchDB, InfluxDB or Neo4j files, or one it could not look into, is kept, listed under `docker-volumes` with its engine and size, and removed only by `--volume`. `worktrees` and `docker-orphans` no longer remove a container's volumes with it: those go through the same check. Containers of a database image are flagged as possibly your local database. Test databases (`docker-tests`, a test container named with `--container`) still go. `docker-cache` and `vm-trim` now run after the other keys.

## [3.6.1] — 2026-12-11

### Fixed
- **release**: 3.6.0 was published without its code, only its version and changelog. This release contains everything listed under 3.6.0: the prompt-cache segment in the status row and the `/loop` note.

## [3.6.0] — 2026-12-11

### Added
- **status row**: when the prompt cache expires if nothing is sent (`cache 42m`, amber in the last 5 minutes), then what the next prompt has to write again (`cache cold · 120K to rewrite`).

### Changed
- **docs**: how to let a skill run unattended in `/loop`, which now asks for approval at each run.
- **plugin.json**: needs Claude Code 2.1.334 or later. An older Claude Code keeps the last version that fits it.

## [3.5.2] — 2026-12-11

### Added
- **malagasy**: `ck-mg fix <wrong> <right> <why>` saves a spelling fix in the dictionary and in the corrections log in one call. A new word is added, a known one gets the misspelling under `not:`, and a misspelled entry is corrected where it is. An entry confirmed by a reference dictionary is never renamed in silence.
- **malagasy**: a reminder hook. When Claude writes Malagasy text into an app, in a locale file (`mg.json`, `values-mg/`, `mg.lproj`…) or straight into a page, it is told to check it with this skill before calling the work done, whatever skill or plugin is building.
- **malagasy**: rules for app text: keys, placeholders and plurals stay untouched, one term per concept in the whole app, short buttons.

### Fixed
- **malagasy**: a spelling fix now always reaches the dictionary, whether you or the skill made it. Before, it only went to the corrections log, and only when you edited text the skill had written.

### Changed
- **implement, social**: Malagasy text and its corrections follow the same path.

## [3.5.1] — 2026-12-10

### Fixed
- **disk-clean**: `ck-disk` could, rarely, read a match as "not found" (a `pipefail` race behind `grep -q`), which could make the temp folder of a running session look abandoned, or a Docker volume look unknown. The checks no longer depend on that pipe.
- **malagasy**: the same race could let `ck-mg` add a word already in the dictionary.
- **tests**: the smoke suite runs shellcheck on every shell script.

## [3.5.0] — 2026-12-10

### Added
- **guide-pdf**: new skill (#2). Turns `docs/spec.md` into an illustrated landscape PDF guide anyone can understand: roles with one fixed colour each, the journey as a numbered flow, phone and desktop mockups, the money, who sees which personal data, what happens when things go wrong, first version and later. One example runs through every page, pages that do not apply are skipped, and example amounts and assumed defaults are marked. Run it again after a spec change and only the affected pages change.
- **guide-pdf**: `ck-guide-render` exports the guide with headless Chrome, needs no PDF library, and writes one preview image per page on every platform. It refuses to export a page with cut, overlapping or tiny text, an arrow over text or with a missing end, an unfilled placeholder, or a file loaded from outside. `ck-guide-render clean` removes the previews, and `ck-disk scan` finds a forgotten folder.

### Changed
- **spec**: the hand-off also prints the `/ck-tools:guide-pdf` line.

## [3.4.1] — 2026-12-10

### Fixed
- **disk-clean**: containers are no longer invisible (#1). The scan lists every one, running or not, as a `stack` (compose or Supabase CLI), a `project` container (mounts a folder of yours) or a `loose` one (plain `docker run`), with image, age, ports, memory and volumes. `ck-disk clean --stop <stack>` stops a stack and keeps its volumes, through `supabase stop` where the CLI is installed; `--container <name>` deletes one loose container with its anonymous volumes. Both act only on an exact name: no category touches a running container, and one that belongs to a stack or mounts your folder is never deleted.
- **disk-clean**: what a stopped test run leaves is now found. `qa-lanes` lists the background test checkouts of ck-code and ck-code-lite (gigabytes of `node_modules` per project), `docker-tests` the stopped containers tests started, `ck-temp` the folders of killed `ck-*` scripts and suites, and `test-temp` the idle temp caches of jest, tsx, Playwright, pytest, Flutter and Go.

### Changed
- **implement**, **pentest**, **demo**: they stop or remove the services and containers they started, and label test containers so `disk-clean` can tell them from yours.

## [3.4.0] — 2026-12-09

### Added
- **spec**: a conversational step before `architect` — it confirms the problem and users first, suggests what you have not thought of (table stakes, differentiators, risks, simplifications, edge paths) for you to pick, cuts the first version to size, and writes `docs/spec.md` with no stack or code, then hands it to `/ck-tools:architect docs/spec.md`.

### Changed
- **architect**: a `docs/spec.md` with no `docs/architecture.md` is now taken as settled input (spec-first) — no product questions, only the technical gaps, and the spec is edited only where the readiness audit fails. The spec template gains an optional `Constraints` line that binds the stack choice; `spec-template.md` and `readiness.md` move to the plugin-wide `references/` so both skills share one copy.

## [3.3.1] — 2026-12-09

### Changed
- **social**: every product video is now built on real captures of the app instead of text-only scenes — proof the product works, not a description of it. Phase 3 captures the screens a post talks about first (`ck-social-render shot <url>`, a frame of a `/ck-tools:demo` recording, or screenshots the user drops in) and the first scene and at least half of them show one, in a window with a slow zoom and a highlight box; a redrawn or mocked UI is never used, and a post with no capture waits as `needs-input`. Captures are deleted with the rest of the media once the post is published.
- **disk-clean**: the `social-media` row also lists the `captures/` folder of published posts.

## [3.3.0] — 2026-12-09 (LTS)

Long-term-support release: the marketplace-wide clean-up of what every session and every run pays for, plus the new `demo` skill. No behaviour change beyond what is listed.

### Added
- **demo**: new skill. Records a demo video of a running web app, one chapter per finished feature, and reports what does not work. The features come from the project's own plan — ck-code stories, ck-code-lite tasks, a ck-oneshot run — or from the README and routes when there is none. `ck-demo` drives a headless Chrome the way a person does (a pointer that moves and clicks, keys typed one by one, captions) and a step fails where a person would be stuck: the control is missing, disabled, covered, or the result never shows; JavaScript errors and 5xx answers are flagged too. Recordings live in `_ck-demo/`, never committed. The run always ends by asking whether to keep or delete the video, the next run asks again about kept ones, and `disk-clean` lists recordings older than a week as `demo-videos`. Needs Node 22, Chrome and ffmpeg; no package to install.
- **social**: rendered media no longer piles up. `ck-social-render clean <post folder>` deletes a post's `video.mp4`, `cover.png` and frame images, and the skill runs it unasked once the post is published on its last planned network; the scene file `video.html` stays, so one render call rebuilds them.
- **disk-clean**: new `social-media` row — the rendered media of `_ck-social` posts whose every calendar row is `published`, and frame folders a killed render left in the temp folder.

### Changed
- **all skills and agents**: every description is now 250 characters or fewer (5,761 → 3,599 characters in total across the listed skills). Descriptions load into every session, and past Claude Code's listing budget they are dropped altogether, which stops a skill from starting on a plain-language request. The triggers stay; the argument lists moved out, since `argument-hint` already carries them.
- **dependency-upgrade**: 2 KB lighter per run — the duplicated file list and the quick-reference table are gone, and each reference is read only at the step that needs it.

### Fixed
- **social**: `ck-social-render` removes its frame folder when ffmpeg fails or the run is interrupted (it did so only on success), and sweeps frame folders older than a day that a killed run left behind.
- **dependency-upgrade**: the edit-routing rule named one private project's repositories and subagents. It now reads the routing from the project's own `CLAUDE.md`, for any project.

## [3.2.0] — 2026-12-09

### Added
- **social**: new skill. Runs a product's social media from the repo in `_ck-social/` — a calendar per campaign, each post written per network (LinkedIn, Facebook, X, Instagram, TikTok) and language, a short video and cover rendered from an HTML scene by the new `ck-social-render`, publishing through a browser the user is signed in to, a 3-line history so nothing repeats, engagement tracking, clean-up of outdated posts and an optional daily preparation task. Every correction becomes a style rule. Publishing, commenting and deleting each wait for the user's yes for that exact post.
- **malagasy**: new skill. Checks, corrects and translates Malagasy text against the open [malagasy-library](https://github.com/ckandrinirina/malagasy-library) (CC BY-SA 4.0) and real sources, and turns every user correction into a logged fix, a dictionary row or — once it repeats — a rule. The new `ck-mg` reads, records and syncs the library; pushing waits for the user's yes per batch.

## [3.1.0] — 2026-12-08

### Added
- **architect**: new skill. From an idea, notes or existing documents it writes `docs/spec.md` and `docs/architecture.md` in the shapes the ck builders digest — requirement IDs with Given/When/Then criteria, typed entities and contracts, a registry-verified stack, decisions with reasons, open questions with defaults — after at most two question rounds, then audits both against a 100-point readiness check and fixes what fails. `--review` audits and fixes existing spec and architecture docs. Hands off to `/ck-oneshot:shot`, `/ck-code-lite:start` or `/ck-code:plan`.

## [3.0.2] — 2026-12-08

### Added
- **disk-clean**: Unity. `unity-library` frees the `Library/` of Unity projects no Editor has open and nobody opened for `CK_DISK_UNITY_DAYS` (30) days, or an hour in a linked worktree; `unity-build-cache` frees closed projects' `Temp/`, `obj/`, `Logs/` and shader, IL2CPP and player-data caches without forcing a reimport; `unity-cache` frees the machine-wide UPM, bee and GI caches and Editor logs, only while no Editor runs; `unity-assetstore` frees downloaded Asset Store packages. `unity-editors` and `unity-modules` report installed Editor versions no project uses and the platform modules of the rest, for uninstalling in Unity Hub; ck-disk never removes them. A project with an open Editor or a leftover `Temp/UnityLockfile` is never touched. SKILL.md grew from 8.6 to 10.4 KB for the Unity keys and their rules.

## [3.0.1] — 2026-12-07

### Added
- **disk-clean**: checks what Claude Code leaves behind and offers to delete it. New keys: `claude-orphans` (tasks whose project folder is gone), `claude-old` (tasks idle more than `CK_DISK_CLAUDE_DAYS` days, default 30), `claude-temp` (per-task temp folders idle a day), `claude-side` (`~/.claude` shell snapshots, file-history, session-env, todos, debug, paste-cache idle 7 days) and `claude-versions` (unused CLI builds). `ck-disk sessions` lists every task with its state, size, folder and first prompt, and `ck-disk clean --session <id>` deletes one. Running tasks, tasks active within the hour and `memory/` folders are never touched. In the desktop app, sidebar sessions are listed too. SKILL.md grew from 6.4 to 8.6 KB to hold the new keys and their safety rules.

## [3.0.0] — 2026-12-02

A stabilization major: every finding of an audit and an independent review, verified and fixed.

### Breaking
- **disk-clean**: a worktree is "finished" only when it has at least one commit made on its own branch and those commits landed. A fresh, fast-forwarded or empty worktree is kept, and so is a finished one that holds ignored non-rebuildable files (`.env*`, databases, keys); their names are listed. Worktrees changed in the last hour keep their build output.
- **disk-clean**: `docker-orphans` refuses a remote Docker (`DOCKER_HOST` not a local socket, or a non-local context) and never reads a path under an unmounted `/Volumes`, `/mnt` or `/media` as gone.
- The retired 5-hour usage window code is gone; an old stored reading of it is dropped on read.
- The disk band keeps one reading per volume instead of one shared reading.

### Fixed
- **pentest**: the `.ck-pentest/` git exclude works in a linked worktree (it failed, leaving PoCs and test credentials untracked-but-visible); PoCs never follow redirects and stay pinned to the target; `--resume`/`--fix` re-check the target; every hunter probe is re-checked against the rules before it runs; a `.localhost`/`.test` target must resolve to loopback.
- **gh-issue, deliver, report**: a title is passed through a quoted heredoc, never inside `"…"`, so `$(…)` in a story heading cannot run.
- **design-brief, showcase**: read the `_ck-code/` and `_ck-code-lite/` layouts (ck-code 7.36, lite 1.28); showcase drops the pre-v7 FEATURE_INDEX fallback.
- **ck-disk**: no crash with `HOME` unset; GNU `stat` order on Linux; failed removals are counted as failed, not freed; paths with spaces are sized; `vm-trim` has a deadline; a malformed `installed_plugins.json` prints no traceback.
- **review-guide**: fetches a PR into `refs/ck-review/N` (works after a force-push); `--staged` and an empty diff are handled.
- `format.sh` follows the crate's Rust edition and never formats `_ck-code/` or `_ck-code-lite/`; read-only skills' `allowed-tools` patterns are word-bounded (`Bash(find *)`).
- The shared bug reporter no longer crashes with `HOME` unset.

### Changed
- The "No AI references" rule lives once in `references/no-ai-references.md`; QUICK REFERENCE / STANDALONE GUIDELINES sections that repeated their skill are gone. pentest (+13 %), review-guide (+11 %) and disk-clean (+10 %) grew for the safety rules above.

## [2.14.0] — 2026-12-02

### Added
- **pentest**: attacks the current repo's web app or API the way a real attacker would, then fixes what it proves. Recon maps routes, the trust model and secrets from the code and runs only the scanners already installed. One new `vuln-hunter` agent per OWASP class (access control/IDOR, injection, XSS, auth and sessions, secrets and crypto, SSRF, files, misconfiguration, business logic, dependencies, LLM prompt injection) traces source to sink. Each finding is proved with a safe PoC against a local app or a staging host the user names and confirms; production and third-party hosts get the white-box pass only. Fixes are test-first on `security/<date>`, and a fix counts only once its PoC fails. The report, PoCs and state stay in a git-excluded `.ck-pentest/`; nothing is committed. `--report-only`, `--fix`, `--resume` and `--class` scope a run. Live-tested on a planted notes app: 13 findings, 9 fixed with 10 regression tests.

## [2.13.0] — 2026-12-01

### Added
- **design-brief**: turns the specs already in any repo (PRD, spec, idea, architecture notes, BMAD or ck-code docs) into `docs/design-brief.md`, a prompt to paste into Claude Design. It confirms the product description in one question round, copies the brief to the clipboard and prints the `/ck-oneshot:shot <sources> <design url>` line that builds from the finished design. The template is ck-code-lite's design brief, so the builders read the result the same way; the plugin doctor fails when the two copies drift.

## [2.12.0] — 2026-12-01

### Changed
- **bmad-guide**: works with every BMAD version. Detection now picks one profile per install — v4 (`.bmad-core`: agents, workflow YAMLs, `core-config.yaml`, story statuses), v6 (`_bmad/_config` manifest and help CSV, `sprint-status.yaml`) or v7 (released 2026-11-29: `bmod.toml` help, `routing.toml`, TOML config layers, the ticket tree and plan-file statuses) — and reports a half-finished v6→v7 migration or two installs side by side. v4 is guided instead of refused, v7 installs are no longer mistaken for v6, and v6.12's relabelled phases are shown as installed. Never runs BMAD's own scripts. SKILL.md grew 11 % (11.1 → 12.3 KB) for the profile dispatch.

### Fixed
- **bmad-guide**: a task or question argument (`/ck-tools:bmad-guide what is sprint planning`) was ignored and answered with the orientation briefing; it is now routed or explained.

## [2.11.0] — 2026-11-27

### Added
- **mod**: a disk-space warning in the band above the prompt. The mod reads free space with `df` once per `disk_check_every` (`hour`, `day`, `week` or `month`; default `day`, shared by every session, hourly while space is short) and, under `disk_alert_free_gb` (20 GB), draws an amber `⛁ 8.2 GB free · /ck-tools:disk-clean` segment, red under a quarter of it, with one toast per step down. `/disk-space` checks now with no model turn; `disk_alert` turns it off.

## [2.10.3] — 2026-11-26

### Fixed
- **disk-clean**: `ck-disk` read an empty `git status` as clean, so a worktree whose status failed (a corrupt index, dubious ownership) was marked finished and removed with `--force`, uncommitted work included. It now fails closed and reports `git status failed`. A finished worktree with a running container is kept, stopped containers go with `docker rm -v` instead of `-f`, and `docker-orphans` never removes a running container.

### Changed
- **status row**: git runs with `--no-optional-locks`, so a background refresh never holds `index.lock` while an agent commits. Session start no longer waits for the first git refresh, and the minute and update-check timers are cancelled before being re-armed.
- **report hook**: reads the plugin manifest only when a Bash result looks like a crash, about 14 ms less on every Bash call.
- **hooks**: the format hook has a 60 s timeout and no longer matches `NotebookEdit`, which it never acted on.
- **CI**: a new `tests/smoke.sh` (ck-disk, the report hook, the format hook) runs on Linux and macOS, with shellcheck on `bin/` and `scripts/`.

## [2.10.2] — 2026-11-26

### Changed
- **deliver**: the `/steward` hint says to keep GitHub auto-merge off, which would otherwise merge the PR as soon as the watch turns it green. Every merge stays a human decision.

## [2.10.1] — 2026-11-26

### Changed
- **deliver**: once a PR is opened, the summary points at Claude Code's built-in `/steward`, which watches the PR and fixes CI, conflicts and review comments, and never merges. `references/native-commands.md` explains why to use it instead of `/ship`, and how to keep its fix commits free of AI attribution.

## [2.10.0] — 2026-11-25

### Added
- **qa-validator**: lists `REPL`, so it can use Claude Code's experimental Code Mode. Without Code Mode the name is ignored.
- **plugin.json**: `engines["claude-code"]` is `>=2.1.287`. Claude Code 2.0.15 to 2.1.75 cannot load a plugin that has it.

### Changed
- **README**: tested against Claude Code 2.1.330.

## [2.9.3] — 2026-11-13

### Changed
- **mod**: in Claude Desktop (and the editor and mobile apps) the status row and weekly limit draw their bars as rounded SVG progress pills, dots between segments and fixed-width digits, since the terminal's `▰▱`/`█░` glyphs and `│` broke up in a proportional font; the terminal row is unchanged.

## [2.9.2] — 2026-11-13

### Security
- **disk-clean**: `ck-disk` runs its embedded Python with `-I`, so a `json.py` in the directory it is started from can no longer run as code (same fix as ck-code 7.29.1 and ck-code-lite 1.20.1).

### Fixed
- **mod**: the band's segments and the mod tests are typed for the newer Claude Code typings (2.1.323), so `claude plugin validate --strict` and the plugin doctor pass again; behaviour is unchanged.

## [2.9.1] — 2026-11-02

### Security
- **mod**: the status row's `git status` and `git diff` run with `core.fsmonitor`, `core.hooksPath`, external diff and textconv turned off, so a cloned repo's own `.git/config` cannot make the minute-by-minute refresh run a command.

## [2.9.0] — 2026-11-02

### Added
- **mod**: a status row above the prompt (git branch, lines added and removed, ahead/behind, untracked files, model, context fill bar, session time) so a `ccstatusline`-style status line is no longer needed; it shares a line with the weekly limit when the terminal is wide. Turned off with the new `status_row` setting.

### Changed
- **mod**: the band, its toasts and `/usage-pace` show the weekly limit only — Claude no longer enforces the 5-hour window, so a 5-hour reading (fresh, or saved by an older ck-tools) is ignored. `/usage-band` now hides the weekly limit alone; the status row stays.

## [2.8.1] — 2026-10-29

### Security
- **report**: the hook keeps its state in a private `~/.cache/ck-report` (mode 700, owner-checked, never through a symlink) instead of a shared `/tmp`, and writes through `mktemp` + `mv`. The context it gives the model is fixed wording only (the error kind, the script and the line), never the captured output line. `file`/`comment` post only drafts under `~/.claude/ck-reports/`, and they are no longer pre-approved in `allowed-tools`. `scrub` also hides `KEY=value` secrets, credentials in URLs, Bearer tokens, JWTs, PEM blocks and base64 that contains `/`.

## [2.8.0] — 2026-10-29

### Added
- **report**: new skill — reports a bug in ck-tools itself as a scrubbed GitHub issue, finds duplicates first, and files only after the user's one yes. A `PostToolUse`/`PostToolUseFailure` hook (`ck-tools-report hook`) spots crashes in the plugin's own scripts and hands them over.

## [2.7.1] — 2026-10-28

### Fixed
- **disk-clean**: `ck-disk` runs git on scanned repositories with `core.fsmonitor`, hooks and the untracked cache switched off, so a cloned repository's config can never run a command during a scan; `qa-logs` deletes files through `find` itself, never by piping paths to `rm -rf`.

## [2.7.0] — 2026-10-28

### Added
- **disk-clean**: measures what dev work leaves on the disk — finished worktrees and kept worktrees' build output across your repos, Docker containers of removed checkouts, unused images and build cache, anonymous volumes, the Colima VM disk (`fstrim`), ck-qa logs, outdated Playwright browsers, unused plugin versions, npm/npx, pnpm, yarn, Homebrew, pip and uv caches — and frees only the categories you pick, through the new `ck-disk` script. Named Docker volumes, unmerged or in-use worktrees and the main checkout's build output are never touched as a group.

## [2.6.0] — 2026-10-22

### Added
- **review-guide**: guides a human through a pull request, branch or diff too large to review in one pass — a one-screen map that tiers every file (read closely, skim, skip), then small dependency-ordered steps with intent, what to check and self-check questions; progress and notes resume across sessions from the git directory, and notes post to the PR only on an explicit yes.
- **understand**: explains a file, codebase, spec, diff, error, config, command or concept as a step-by-step guide (TL;DR, map, walkthrough with `file:line` references, pitfalls, self-check questions) in the user's language, with `--quick`/`--deep` depth.

## [2.5.1] — 2026-10-16

### Fixed
- **format hook**: `scripts/format.sh` now matches ck-code's gated formatter — files outside the project are never touched, and prettier, ruff/black and shfmt run only when the project has their config; before, any installed prettier reflowed Markdown and YAML in every repo (and rewrote inline code spans).
- **gh-issue**: `disable-model-invocation` dropped — `implement` hands off to it through the Skill tool, which the flag silently blocked, so answering Yes created no issue. The description now limits it to explicit requests and that hand-off.
- **mod**: the `session.start` and `session.measure` handlers swallow a failed store, toast or command call and always continue the chain; a failed update check no longer hides the usage band.
- **mod**: a failed update check (offline, non-ok, malformed reply) is recorded and waits 6 hours like a success, instead of refetching at every session start.

## [2.5.0] — 2026-10-16

### Added
- **mod**: update check — when the public marketplace serves a newer ck-tools than the one the session loaded, one toast per new version and a row above the prompt (`/plugin update ck-tools@ck-marketplace`, then restart) until it is updated, so a project left on an old install is told. The latest version is read from the published `marketplace.json` at most every 6 hours and cached in the plugin store; a `--plugin-dir` checkout is never checked, and the `update_check` setting, `CK_UPDATE_CHECK=off` or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` turns it off. `hooks/mod/update.tsx` and `tests/mod/update.test.tsx` are kept word for word in ck-code, ck-code-lite and ck-tools.

## [2.4.0] — 2026-10-14

### Added
- **mod** (new, `hooks/mod/`): a band above the prompt with the 5-hour and weekly plan limits: a bar, the share used, a pace verdict (`✓ safe`, `⚠ tight`, `✗ out in 1h30m`, `✗ limit hit`) and the time to each reset. One row, or one row per window in a narrow band; the other mods' bands (ck-code, ck-code-lite) draw under it.
- **mod**: toasts once per window at each threshold (`usage_alert_at`, 80% and 95% by default) and once when the pace runs the window out before its reset, de-duplicated across sessions.
- **mod**: the last reading is kept in the plugin store, so a new session draws the band at once, marked with its age.
- **commands**: `/usage-pace` (the full report) and `/usage-band` (hide or show), both with no model turn.
- **settings**: `usage_band`, `usage_alerts`, `usage_alert_at`.
- **tests**: `tests/mod/` (18 offline tests, `claude plugin test`), run in the new CI workflow.

## [2.3.1] — 2026-10-13

### Fixed
- **showcase**: reads ck-code v7's `tasks/EPICS_INDEX.md` (regenerating it with `ck-index` when available), falling back to the pre-v7 `FEATURE_INDEX.md` — feature status and "Coming soon" marks work again on current projects.
- **implement / qa-validator**: the dispatch now passes the absolute `detection.md` path, so the weak-code scan (including the hard-coded-credentials FAIL) runs instead of being skipped or improvised.
- **gh-issue**: batch creation points to `/ck-code:plan --publish`, not the retired `/ck-code:to-issues`.
- **README**: the slash-command table lists `/ck-tools:bmad-guide`.

## [2.3.0] — 2026-09-09

### Added
- **references/rtk.md** (new): RTK is an optional third-party `PreToolUse` hook that filters command output before it reaches context. Documents the command forms it recognizes, which commands it cannot help (`yarn`, `mvn`, `gradlew`, `npm install`), and the rule that a skill must never hardcode an `rtk` prefix.

### Changed
- **implement/references/detection.md**: the Node test command resolves to `npm run test` / `pnpm run test` rather than the `npm test` shorthand — exact aliases, but only the long form is filtered by RTK. `yarn test` is unchanged; RTK has no yarn filter.
- **references/native-commands.md**: new RTK section linking the full contract.

## [2.2.4] — 2026-08-31

### Added
- **deliver / dependency-upgrade / implement / release-prep / showcase**: `effort:` frontmatter, so each skill runs at its own reasoning tier instead of inheriting the session's level.
- **bmad-guide**: read-only tier matching ck-code's guide skills — `effort: low`, `model: haiku`, `context: fork`, `agent: Explore`, plus `allowed-tools` and `disallowed-tools`; a purely read-only orientation now costs a cheap model in a forked context.
- **qa-validator**: `effort: low` and `experimental.cacheTtl: "1h"`, a new per-agent prompt-cache TTL that avoids re-caching the agent's system prompt on repeated dispatch.

### Changed
- **references/native-commands.md**: documents `/code-review`'s effort levels (`low`…`max`, `ultra`), its `/review` alias and `--comment`, `/effort`'s new per-model default, and `/loop`; the effort note now describes the `effort:` frontmatter every skill sets.


## [2.2.3] — 2026-08-03

### Changed

- **release-prep**: description rewritten to trigger conditions only (746 → 416 chars).
  It was summarizing the workflow — the phases, the outputs, the resume behaviour — which
  both overran the 500-char limit and made the skill harder to match against a real
  request. The `never auto-commit, auto-push, or auto-tag` guarantee it stated is
  unchanged; it was already a hard rule in the skill body.
- **dependency-upgrade**: same fix (591 → 341 chars) — the dated-folder layout, phase
  order, and risk matrix are workflow detail, not triggers.

Both descriptions now pass `plugin-doctor.sh` with no warnings. No behaviour changes.

### Changed
- **bmad-guide / deliver / showcase**: dropped the default-valued `disable-model-invocation: false` frontmatter line.

## [2.2.1] — 2026-07-29

### Fixed
- **native-commands**: `/fast` guidance no longer pinned to Opus 4.8 — it is available on Opus 5 and 4.x.
- **hooks**: the auto-format hook also matches `MultiEdit` and `NotebookEdit` tool calls.

## [2.2.0] — 2026-07-24

### Added
- **bmad-guide**: new read-only skill that orients you in a project using the BMAD Method — detects the installed version and how it is invoked, explains the flow, reads where the project actually stands, and routes a task to the exact workflow to run next without executing it.

## [2.1.1] — 2026-06-12

### Changed
- **showcase**: the generated site is now packaged as its own independent git repo + public GitHub repo (`<project>-showcase`), gitignored from the main project. Added a skill-managed `showcase.config.json` and site `README.md` recording the product snapshot, theme, sections, source commit, deploy target, and per-file checksums — making re-runs an intelligent UPDATE (diff project changes, refresh only affected sections, preserve manual edits) instead of a rebuild.

## [2.1.0] — 2026-06-12

### Added
- **showcase**: new skill that analyzes a product (ck-code architecture docs first, else README/manifests/codebase), builds a modern Astro presentation website themed after the app — hero, features, mobile/desktop/web platform sections, getting-started, and changelog — and guides deployment to a free host (GitHub Pages, Vercel, Netlify, Cloudflare Pages) or an existing server. No tech-stack section; publishes only with user approval.

## [2.0.3] — 2026-06-09

### Changed
- **qa-validator**: pinned the agent to the `fast` (Haiku) tier so QA passes dispatched by `implement` (and other ck-tools skills) run on the cheapest model in their own context, keeping verbose test/lint output off the dispatching session.

## [2.0.2] — 2026-06-04

### Added

- **dependency-upgrade**: New ck-tools-local subagent fan-out contract (`references/subagent-fanout.md`) plus gated read-only fan-out in Phase 1.2 classification — with ≥8 outdated/audit findings, one investigator per package greps usage and fetches migration notes concurrently, then the orchestrator merges and authors `critical-files.md`. Investigation only: all of Phase 2 (install, lockfile writes, shared build/test, fail-fast gate) and SOKA subagent routing stay strictly sequential; below ~8 findings, classification runs inline.

## [2.0.1] — 2026-05-29

### Fixed

- **plugin**: removed the redundant `"hooks": "./hooks/hooks.json"` key from the manifest — the standard `hooks/hooks.json` is loaded automatically, so declaring it again triggered a "Duplicate hooks file detected" load error at startup.

## [2.0.0] — 2026-05-29

### Added

- **hooks**: new `PostToolUse(Write|Edit)` hook best-effort auto-formats touched files (prettier/rustfmt/ruff/black/gofmt/shfmt, no-op when the formatter is absent). `command`-type — zero model-token cost.
- **native-commands** (new `references/native-commands.md`): maps Claude Code built-ins to ck-tools skills — `/goal` for autonomous verification loops, `/code-review --fix` pre-PR, and an intelligent `/fast` decision table. Linked from `implement` and `deliver`.

### Changed

- **token efficiency**: added `effort: low` to `gh-issue`.

## [1.0.6] — 2026-05-29

### Changed

- **plugin.json**: added `$schema`, `displayName`, `homepage`, `repository`, and `keywords` metadata so the plugin presents richer info in the `/plugin` marketplace UI and validates under `claude plugin validate --strict` (additive only, no behavior change).

## [1.0.5] — 2026-05-22

### Added

- **dependency-upgrade, implement**: effort-aware behavior via `${CLAUDE_EFFORT}` — both skills now scale their depth to the active effort level (low = safe/minimal, medium = standard flow, high/xhigh/max = deep research, full risk/SOLID review, and expanded verification).

## [1.0.4] — 2026-05-11

### Changed

- **implement**: enforces SOLID twice — design pass in Phase 3 step 3 (appends a `## SOLID Design` section to STORY.md using a one-line-per-principle template) and inline compliance check in Phase 4 step 3 (surfaces violations as refactor items against the diff). Both passes skip for trivial changes (typo, single-line rename, comment edit, single-line value tweak). New `references/solid-review.md` holds templates, skip table, and common refactorings. Implementation Summary records the SOLID outcome. Matches `ck-code/build` rigor while keeping the on-the-go ergonomics.

## [1.0.3] — 2026-05-07

### Added

- `CHANGELOG.md` — full release history in Keep a Changelog format, from v0.1.0 to present.

## [1.0.2] — 2026-05-06

### Added

- **implement**: `## Unplanned Changes` story-file section — any code change made outside the Phase 2 planned files list (drive-by fix, unscoped refactor, new file/function) must be logged at the moment it happens (`- <path> — <what> — <why>`). Coexists with `## Files Touched` and `## Deferred Follow-ups`. Implementation Summary records an unplanned-changes count.

## [1.0.1] — 2026-05-06

### Changed

- **deliver**: rewrites commit & PR templates for stakeholder readability — drops story IDs, AC checklists, test-count tallies, class/function names, and file paths from commit bodies and PR bodies. Subject lines stay in conventional-commit format.

## [1.0.0] — 2026-05-05

### Added

- **implement**: on-the-go story implementation for any project — writes a STORY.md, asks for story approval, optionally links a GitHub Issue (with project assignment), implements with TDD, runs tests and lint, then asks for final approval before marking done.
- **gh-issue**: create a single GitHub Issue from free-text intent or a `--story <path>` file, with interactive GitHub Project assignment.
- **deliver**: commit staged/unstaged changes with a conventional-commit message and optionally open a pull request. Project-agnostic.

### Changed

- **implement**: Phase 2.3 pre-implementation GitHub Issue opt-in (uses `gh-issue` skill, handles project assignment).
- **implement**: Phase 2.5 story review gate — user must approve STORY.md before any code is written.
- **implement**: Phase 6.5 skipped when Phase 2.3 already created an issue.
- README fully updated: all five skills and slash commands documented, design principles corrected.

## [0.5.3] — 2026-05-05

### Docs

- **implement**: added implement skill and slash command to README.

## [0.5.2] — 2026-05-05

### Fixed

- **implement**: Phase 2.3 — before story approval, ask user if they want to create a linked GitHub Issue (using `gh-issue` skill, which also handles GitHub Project assignment interactively).
- **implement**: Phase 6.5 now skipped when Phase 2.3 already created an issue.

## [0.5.1] — 2026-05-05

### Fixed

- **implement**: Phase 2.5 story review gate — asks user to approve the story before any implementation begins.

## [0.5.0] — 2026-05-05

### Added

- **gh-issue**: new skill that creates a single GitHub Issue from free-text intent or a `--story <path>` reference, with optional add to a GitHub Project (`--project <N>` flag, or interactive opt-in at confirmation). Project-agnostic — pairs with `ck-code:to-issues` for batch flows.
- **implement**: new opt-in Phase 6.5 that asks one yes/no question after the manual review gate to optionally invoke `gh-issue` with the accepted STORY.md. Default is No; silent issue creation is never performed.

## [0.4.0] — 2026-05-05

### Added

- **deliver**: project-agnostic skill for committing changes and optionally opening a pull request on any git repo. Supports selective staging, conventional-commit message crafting, optional push, and optional PR with destination prompt. Hard rule against AI references in any commit, PR, or branch name.

## [0.3.0] — 2026-05-05

### Added

- **implement**: on-the-go feature/fix/refactor implementation skill with TDD gate.
- **qa-validator**: reusable QA validation agent.

## [0.2.1] — 2026-04-29

### Added

- **release-prep**: Phase 8 — interactive release PR creation via `gh pr create`. PR body includes the changelog section, a collapsible file diff stat, and the full list of included PRs/commits. Falls back to a copy-paste command when `gh` is not authenticated.
- **release-prep**: Phase 1 now captures `DIFF_STAT` and `DIFF_NAME_STATUS` via `git diff` (three-dot range, matching GitHub's PR diff view) as supplementary reference alongside commits.

### Changed

- **release-prep**: Phase 3 cross-references `DIFF_NAME_STATUS` to flag file-level changes not described in any commit, and uses it as ground truth for the "no public API file changed" heuristic.
- ~150 tokens trimmed across `SKILL.md`, `workflow.md`, and `templates.md` with no loss of meaning.

## [0.2.0] — 2026-04-29

### Added

- **release-prep**: new skill `/ck-tools:release-prep` — prepares a production release end-to-end given a source and target branch. Diffs branches, classifies changes for semver, writes changelog in Keep a Changelog format, bumps version file, prints annotated `git tag` command, and emits a deployment announcement. Supports `--lang`, `--bump`, `--prerelease`, `--dry-run`. Re-callable and idempotent.

## [0.1.1] — 2026-04-29

### Changed

- Distribution: `ck-tools` is now distributed exclusively through `ck-marketplace` (the same marketplace as `ck-code`). Removed standalone `.claude-plugin/marketplace.json`.

## [0.1.0] — 2026-04-29

### Added

- **dependency-upgrade**: phased, snapshot-tracked dependency upgrade. Each upgrade lives in a self-contained dated cycle folder (`docs/dependency-upgrade/<YYYY-MM-DD>/`). Phases: foundation → security CVEs → minors/safe majors → framework majors → deferred majors. Snapshots captured before and after every phase. Resumable. Detects npm/yarn/pnpm.
