---
name: disk-clean
description: Use when the disk is full or filling up, when dev work leaves space behind — git worktrees, Docker, Colima, test logs, package and Playwright caches, Unity Library folders, temp folders, old builds — or when the user asks what is using disk space.
argument-hint: "[--root <dir>]…"
allowed-tools: Bash(ck-disk *) Bash(df *) mcp__ccd_session_mgmt__list_sessions
effort: medium
---

# Disk Clean — Find What Dev Work Left Behind, Free What the User Picks

Measures every place dev work quietly fills the disk, then frees exactly the categories the
user selects. Everything a category removes can be rebuilt or downloaded again, or belonged
to a checkout that no longer exists. Docker containers go only one by one, by name. Uncommitted, unmerged or in-use work is never touched. Only test databases go with a category; a volume that holds database files is the user's until they name it.

`ck-disk` (this plugin's `bin/`) does the measuring and the deleting. The safety rules live
in its code, not in this prose.

## INPUT

`$ARGUMENTS` — optional `--root <dir>`, repeatable: where git repositories are looked for
(depth ≤ 3). Default: `CK_DISK_ROOTS` (colon-separated), else `~/Dev`, `~/dev`, `~/Projects`,
`~/projects`, `~/code`, `~/src`, `~/work`, plus the current repository.

## PHASE 1: SCAN

```bash
df -h /
ck-disk scan
```

Pass every `--root` through to `ck-disk`. Each row is `<key> <size> <what>`, followed by its
detail lines. Show the user one table, largest first, with the free space from `df` above it.
The keys it can print:

| Key | What it frees |
|---|---|
| `worktrees` | linked worktrees whose branch has commits of its own that all landed, clean, free of non-rebuildable ignored files and not locked by a live process — removed with their branch and their stopped Docker containers (their volumes only when they hold no database); a fresh worktree with no commits yet, or one with a running container, is kept |
| `worktrees-kept` | report only — worktrees with no commit of their own yet, or finished ones holding ignored files that cannot be rebuilt (`.env`, `*.db`, keys; `node_modules`/build output do not count), with those files named; never offered, never removed |
| `worktree-builds` | `target/`, `node_modules/`, … in worktrees kept for unmerged, uncommitted or recently touched (last 60 min) work — source and commits stay |
| `docker-orphans` | stopped containers (and that worktree's own compose volumes that hold no database) whose working directory no longer exists — running ones are listed, never removed; refused when `DOCKER_HOST` points at a remote daemon or the Docker context is not local, and a directory under an unmounted `/Volumes`, `/mnt` or `/media` is never read as gone |
| `docker-containers` | every container, kept unless the user names it (1.2): `stack` (compose or Supabase CLI project), `project` (mounts a folder of the user's), `test` (started by a checkout's tests or Testcontainers), `loose` (a plain `docker run`) |
| `docker-tests` | the stopped `test` containers, with their anonymous volumes |
| `docker-cache` | images no container uses and the build cache — pulled or rebuilt again on demand |
| `docker-anon` | anonymous volumes no container uses that `ck-disk` looked into and found no database files in — one holding Postgres, MySQL, MongoDB, Redis, SQLite… data, or that could not be looked into, is listed under `docker-volumes` instead |
| `docker-volumes` | volumes no container uses that hold or may hold a database: every **named** one, and the anonymous ones holding database files (a local dev database whose container is gone keeps its data in one) — listed with the engine and size, never offered as a group |
| `vm-trim` | the Colima VM disk on the host: `fstrim` returns space freed inside the VM to macOS |
| `qa-lanes` | background-test checkouts of ck-code / ck-code-lite in `~/.ck-qa/lanes` that no run holds and none used for an hour — `node_modules` and build output included; the next background run makes its own again |
| `ck-temp` | temp folders a killed `ck-*` script or test suite left, idle for a day |
| `test-temp` | temp caches of test runners (jest, tsx, Playwright) idle for an hour, and run folders (Playwright, pytest, Flutter, Go) idle for a day |
| `qa-logs` | `ck-qa` / `ck-lite-qa` logs and run records older than a day |
| `demo-videos` | `/ck-tools:demo` recordings in `_ck-demo/` older than `CK_DISK_DEMO_DAYS` (default 7) days — video, report and scenario; the demo is recorded again on demand |
| `social-media` | `video.mp4`, `cover.png`, frame images and `captures/` of `_ck-social` posts whose every calendar row is `published`, and frame folders a killed render left in the temp folder — the scene file `video.html` stays and `ck-social-render` rebuilds them |
| `replicate-cache`, `playwright-old`, `plugin-cache` | ck-replicate browser profiles, outdated Playwright browsers, plugin versions no install uses |
| `npm`, `pnpm`, `yarn`, `brew`, `pip`, `uv` | package-manager caches, through each tool's own clean command (npm also drops `~/.npm/_npx`) |
| `unity-library` | `Library/` of Unity projects no Editor has open and nobody opened for `CK_DISK_UNITY_DAYS` (default 30) days — an hour for a project in a linked worktree; the next open reimports the whole project |
| `unity-build-cache` | `Temp/`, `obj/`, `Logs/` and `Library/` shader, IL2CPP and player-data caches of closed Unity projects — rebuilt without a reimport |
| `unity-cache` | Unity's machine-wide package (UPM), build (bee) and GI caches and Editor logs — offered only while no Unity Editor runs |
| `unity-assetstore` | downloaded Asset Store packages — downloaded again from Package Manager > My Assets |
| `unity-editors`, `unity-modules` | report only — installed Editor versions no project under the roots uses, and the platform modules (Android, WebGL, iOS…) of the ones in use; Unity Hub uninstalls them, never `ck-disk` |
| `claude-history` | report only — the total of every Claude Code task (transcript) |
| `claude-orphans` | tasks whose project folder no longer exists (a removed worktree or checkout) |
| `claude-old` | tasks idle for more than `CK_DISK_CLAUDE_DAYS` (default 30) days |
| `claude-temp` | Claude Code's per-task temp folders (`/tmp/claude-<uid>`: scratchpads, task output) idle for a day |
| `claude-side` | `~/.claude` shell snapshots, file-history, session-env, todos, debug and paste-cache entries idle for 7 days |
| `claude-versions` | CLI builds in `~/.local/share/claude/versions` that no `claude` command resolves to, except the newest |

A task (session) that is running, is this one, or was active within the hour is `live` in
`ck-disk`'s code and never removed; a project's `memory/` folder is never touched.

### 1.1 Tasks, one by one

When the user wants to see their tasks, or the scan shows `claude-old` or `claude-orphans`, run
`ck-disk sessions`: every task with its state (`live`, `orphan`, `old`, `keep`), last use,
size, id, folder and first prompt, newest first. Show it as a table, grouped by folder.

In the desktop app, when `mcp__ccd_session_mgmt__list_sessions` is available, list the sidebar
sessions too, with their state and last activity, so the user sees every task in one place.

### 1.2 Containers, one by one

`docker-containers` is never an option of Phase 2's questions. When the scan prints it, show its
lines grouped, then ask **one** separate `AskUserQuestion` (`multiSelect: true`, at most four options,
the rest listed for "Other"), with nothing preselected or recommended:

- **Stop** a `stack` or `project` line: frees memory, not disk. Its data stays.
- **Delete** a `test` or `loose` line, with its anonymous volumes. A database in one is lost; a named volume stays.
  A line flagged `database image` may be the database the user tests their site against locally: say so in its description.

Put image, age, ports and memory in each description. A name containing "test" is a hint, not
proof, and no open connection does not mean unused. A stack is kept unless the user says it is idle.
Say before they choose that deleted containers, and those `supabase stop` removes, leave images that
then count as `docker-cache` and named volumes that count as `docker-volumes` on the next scan.

## PHASE 2: CHOOSE

Ask with **one `AskUserQuestion` call** (`multiSelect: true`), with only the rows the scan
printed. Each option's label is the key and its size. Group the options into at most four
questions:

1. **Worktrees, projects and tasks**: the largest four of `qa-lanes`, `worktrees`, `worktree-builds`, `unity-library`, `claude-orphans`, `claude-old`
2. **Docker**: the largest four of `docker-cache`, `docker-anon`, `docker-tests`, `docker-orphans`, `vm-trim`
3. **Caches and leftovers**: the largest four of `test-temp`, `ck-temp`, `qa-logs`, `unity-build-cache`, `unity-cache`,
   `unity-assetstore`, `claude-temp`, `claude-side`, `claude-versions`, `plugin-cache`,
   `playwright-old`, `replicate-cache`, `social-media`, `demo-videos`
4. **Package managers**: the largest four of `npm`, `pnpm`, `yarn`, `brew`, `pip`, `uv`

A row left out of its question can still be named in "Other", and so can task ids from
`ck-disk sessions` (a full id or a unique 8-character prefix).

Name what a choice costs in its description. `brew` removes old formula versions. `npm`,
`pnpm` and `docker-cache` mean the next install or pull downloads again. `playwright-old`
re-downloads for a project pinned to an older Playwright. `claude-orphans`, `claude-old` and a
named task delete the conversation for good: it can no longer be resumed. `unity-library` means a full reimport of each project on its next open (minutes to an hour).

`worktrees-kept`, `claude-history`, `unity-editors` and `unity-modules` are report only: show them in the table, never as an option. For `unity-editors`, name each version with the Unity Hub steps to uninstall it (*Installs → gear → Uninstall*); for `unity-modules`, the platforms the person may not build for.

Desktop sidebar sessions are never deleted here. Archiving one is offered only for a session
the user names, through `mcp__ccd_session_mgmt__archive_session`; deleting one is left to
the user in the app.

`docker-volumes` are never offered as a group. List them in text with their engine and size, say
that each one may be a database the user tests against, and that it goes only when they name it.

## PHASE 3: CLEAN

```bash
ck-disk clean worktrees docker-cache npm
ck-disk clean --volume old-project_pgdata
ck-disk clean --session 8c93f173
ck-disk clean --stop old-shop --container my-test-redis
df -h /
```

Only the selected keys, plus `--volume <name>` for each named volume, `--session <id>` for each
task, and `--stop <stack>` or `--container <name>` for each container line the user picked. Then
report what `ck-disk` printed and the free space before and after.

## PHASE 4: PREVENT

Close with the settings that stop the regrowth, and include only the ones that apply:

- **ck-code / ck-code-lite** remove the stopped containers and unused volumes their QA runs
  created, prune their own logs after 7 days (`CK_QA_KEEP_DAYS`), and free a worktree's
  containers when they reclaim or remove it. Each build ends with `ck-qa tidy` (`ck-lite-qa tidy`),
  which removes the tests' containers and the background checkout, so `docker-tests` and `qa-lanes`
  only fill when a session was stopped before it. `/ck-code:doctor` warns on a removed worktree's
  containers.
- **Colima**: the VM disk grows to its `disk:` size in `~/.colima/default/colima.yaml` and
  never shrinks by itself. Suggest running `/ck-tools:disk-clean` with `vm-trim` after big
  Docker cleanups, or a smaller `disk:` on the next `colima delete`.
- **Claude Code tasks**: `cleanupPeriodDays` in `~/.claude/settings.json` (default 30) makes
  Claude Code prune old transcripts itself; `CK_DISK_CLAUDE_DAYS` sets what `claude-old` offers.
- **Unity**: one Editor version per project line, installed with only the platform modules
  you build for (each is 2–7 GB); uninstall old versions in Unity Hub after an upgrade. Cap the
  GI cache in *Preferences → GI Cache → Maximum Cache Size*. With ck-unity, a worktree's
  `Library/` is a copy-on-write clone on APFS, so it costs space only as it diverges; removing
  finished worktrees frees it.
- **pnpm**: a store for each major (`v10/`, `v11/`) stays after the project moves on. `pnpm
  store prune` only prunes the running major.

## RULES

- **Never delete anything the user did not select** in Phase 2 — one selection, one `ck-disk clean` call, nothing added afterwards.
- **Never run `docker system prune`, `docker volume prune` or `docker compose down -v` yourself** — they reach named volumes that hold dev databases; Docker goes through `ck-disk` keys only.
- **Never stop or delete a container with `docker` yourself**, and never `docker compose down` — it detaches anonymous volumes, so a database in one looks empty on the next start. Use `--stop` and `--container`, with names the user picked.
- **Never remove a Docker volume that holds or may hold a database unless the user named it** — only test databases go automatically, with their test containers; `docker-volumes` is never a group option.
- **Never delete anything under `~/.claude` with `rm`** — tasks go only through `claude-orphans`, `claude-old` or `--session <id>`, which keep `memory/` and every live task.
- **Never delete or archive a desktop sidebar session the user did not name** — archive through the app's own tool, never delete.
- **Never delete a main checkout's build output, an unmerged branch, or a worktree with uncommitted changes or a live lock** — `ck-disk` refuses them; never work around it with `rm`.
- **Never remove a Unity Editor or module** — `unity-editors` and `unity-modules` are report only; Unity Hub owns its installs.
- **Never use `sudo` on the host** — `vm-trim` runs `fstrim` inside the Colima VM only.
