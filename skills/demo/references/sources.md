# Where the features and the start command live

Read by `demo` in Phase 1 and 2. Detect once, from the repository root:

```bash
ls -d _ck-code/tasks _ck-code-lite/tasks/PLAN.md .ck-oneshot _ck-code/docs/architecture _ck-code-lite/docs/ARCHITECTURE.md 2>/dev/null
```

## ck-code — `_ck-code/tasks/` exists

- **Features**: one per finished story. Stories are
  `_ck-code/tasks/<plan>/epics/NN_<epic>/stories/SS_<story>.md`; the YAML frontmatter holds
  `status:`. Take `status: done` only:

  ```bash
  grep -l '^status: done' _ck-code/tasks/*/epics/*/stories/*.md
  ```

  Each file's title is the feature name and its `## Acceptance Criteria` list is what the
  chapter must prove. Group chapters by epic (the `NN_<epic>` folder; `EPIC.md` names it). The
  chapter `id` is the story id `EE-SS`. `todo`, `doing` and `bug` stories are left out; name
  the `bug` ones in the report as already known.
- **What the screens are**: `_ck-code/docs/architecture/features/<slug>/index.md`, and
  `folder-structure.md` for where routes and components sit.
- **Start command**: `_ck-code/docs/architecture/tech-stack.md`, else the manifest (below).
- Never edit a story, a view or `_ck-code/` from this skill; a broken feature goes to `/ck-code:fix`.

## ck-code-lite — `_ck-code-lite/tasks/PLAN.md` exists

- **Features**: one per `done` task, from the table at the top of the plan:

  ```bash
  grep -E '^\| T-[0-9]+ \|.*\| done \|' _ck-code-lite/tasks/PLAN.md
  ```

  What each chapter must prove is the task's `### Acceptance` list: `ck-lite criteria T-02 T-05`
  when ck-code-lite is installed, else read only those tasks' `## T-NN` sections (`Grep` the
  header for its line, `Read` from there), never the whole file. The meta line's `group:` is the
  feature the chapters are grouped by. The chapter `id` is `T-NN`.
- **What the screens are**: `_ck-code-lite/docs/ARCHITECTURE.md` (and `docs/areas/` when split).
- **Start command**: `## Commands` in `ARCHITECTURE.md` (`start:` when present), else the manifest.
- Never edit `PLAN.md`: it is written through `ck-lite` only.

## ck-oneshot — `.ck-oneshot/` exists (a run not handed over yet)

- **Features**: the `done` units of `.ck-oneshot/PLAN.md` (the same table and sections as
  ck-code-lite; same `grep` on that path), with `.ck-oneshot/digest.md` naming the requirement
  each one serves.
- **Start command and address**: `## Commands` in `.ck-oneshot/ARCHITECTURE.md` — `start:`
  and `smoke:` (the URL that answers once the app is up).
- After the hand-over the project is in the ck-code-lite layout: use that section.

## No plan

- **Features**: the README's feature list, then the app's routes or pages (`app/`, `pages/`,
  `src/routes/`, the router file), one chapter per page a user can reach and what they do there.
  Say that the list came from the code, and that no acceptance criteria back it.
- **Start command**, from the manifest:

| Manifest | Start | Usual address |
|---|---|---|
| `package.json` | the `dev` script, else `start` (`npm run dev`) | the port the script or the framework prints (`3000`, `5173`, `4321`) |
| `pyproject.toml`, `manage.py` | `python manage.py runserver`, `uvicorn <module>:app`, `flask run` | `8000`, `5000` |
| `Gemfile` (Rails) | `bin/rails server` | `3000` |
| `go.mod`, `Cargo.toml` | the README's run command | as the README says |
| a static site | `python3 -m http.server 4173 --bind 127.0.0.1` in its folder | `4173` |

A Tauri or Electron app is recorded through the dev server of its web front-end. A
project with `docker compose` as its documented start uses that.
