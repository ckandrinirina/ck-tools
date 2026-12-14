# ck-tools — Utility Toolkit Plugin for Claude Code

> A growing collection of optional, repo-level utility skills for [Claude Code](https://www.anthropic.com/claude-code). Designed to coexist with [ck-code](https://github.com/ckandrinirina/ck-code) without overlapping its spec-driven workflow.

`ck-code` is for **delivering features** (design → plan → build → ship).
`ck-tools` is for **the surrounding work** — implementing quick tasks, filing
issues, upgrading dependencies, preparing releases, and committing changes.

## Skills

| Skill | Purpose |
|---|---|
| [`bmad-guide`](./skills/bmad-guide/SKILL.md) | Read-only guide to the [BMAD Method](https://docs.bmad-method.org) install in the current project, for every version — v4 (`.bmad-core`), v6 (`_bmad/_config`) and v7 (skills with `bmod.toml`, ticket tree). Detects the version and invocation surface from the install's own files, flags a half-finished v6→v7 migration, explains the flow as that version defines it, reads where the project sits from its stories, sprint status or ticket tree, and routes a task to the exact workflow, skill or agent to run next — then hands off. Install-driven rather than hardcoded; checks the web only when BMAD is missing, unrecognised, or you ask about upgrading. Never runs BMAD or its scripts and never writes a file. |
| [`deliver`](./skills/deliver/SKILL.md) | Commit staged or unstaged changes with a conventional-commit message and optionally open a pull request. Project-agnostic — no story or epic format required. |
| [`dependency-upgrade`](./skills/dependency-upgrade/SKILL.md) | Phased, snapshot-tracked dependency upgrade. Each cycle is a self-contained dated folder so the same repo can run an upgrade every quarter or year with a permanent audit trail. Re-callable to resume an in-progress cycle. |
| [`spec`](./skills/spec/SKILL.md) | Think a vague idea through before the architecture. Confirms the problem and users first, then suggests what you have not thought of — table stakes, differentiators, risks, simplifications, edge paths — for you to pick, cuts the first version to size, and writes `docs/spec.md` (requirements with Given/When/Then criteria, journeys, data, interfaces, out of scope; no stack, no code). Hands off to `/ck-tools:architect docs/spec.md`, which takes it as settled input. `docs/spec.md` already there → refines it in place, keeping its IDs. |
| [`architect`](./skills/architect/SKILL.md) | Write a build-ready `docs/spec.md` (requirements with IDs and Given/When/Then criteria, entities, interfaces, journeys, NFRs, out of scope) and `docs/architecture.md` (stack with registry-verified versions, components, data model, typed contracts, security, testing, decisions with reasons) from an idea or existing docs, in at most two question rounds. Audits both against a 100-point readiness check and fixes the gaps, so `/ck-oneshot:shot`, `/ck-code-lite:start` or `/ck-code:plan` build without guessing. `--review` audits and fixes existing docs. |
| [`design-brief`](./skills/design-brief/SKILL.md) | Turn the specs already in a repo — PRD, spec, idea, architecture notes, BMAD or ck-code docs — into one design brief to paste into [Claude Design](https://claude.ai/design). Confirms what it understood in a single question round, writes `docs/design-brief.md`, copies it to the clipboard, then prints the `/ck-oneshot:shot` command that builds from the finished design link. Writes nothing else. |
| [`guide-pdf`](./skills/guide-pdf/SKILL.md) | Turn `docs/spec.md` into an illustrated PDF guide anyone can understand: who does what with one colour per role, the journey as a numbered flow, phone and desktop mockups, where the money goes, who sees which personal data, what happens when things go wrong. One example runs through every page, all drawings are vector, pages that do not apply are skipped, and examples and assumed defaults are marked. `ck-guide-render` checks every page for cut or overlapping text and misplaced arrows before it writes `docs/guide.pdf`; run it again after a spec change and only the affected pages change. Needs Node and Chrome. |
| [`disk-clean`](./skills/disk-clean/SKILL.md) | Free the disk dev work quietly fills. Scans your repos and machine for finished git worktrees, build output in kept worktrees, Docker containers of removed checkouts, unused images and build cache, anonymous volumes that hold no database, the Colima VM disk, test logs, outdated Playwright browsers npm/npx, pnpm, Homebrew, pip and uv caches, and what Claude Code leaves behind: tasks whose project is gone or idle for 30 days, its temp folders, side files in `~/.claude` and old CLI builds. `ck-disk sessions` lists every task so you can delete them one by one. Shows sizes, then frees only what you pick. Unmerged, fresh (no commit of their own yet), recently touched or in-use work, named Docker volumes and any volume holding database files (only test databases go automatically), running tasks and memory folders are never deleted; Docker orphans are only judged on this machine's own Docker. Also lists the rendered media of published social posts (`social-media`). |
| [`gh-issue`](./skills/gh-issue/SKILL.md) | Create a single GitHub Issue from free-text intent or a story file, with optional assignment to a GitHub Project. Mirrors `gh issue create` flag style. |
| [`report`](./skills/report/SKILL.md) | Report a bug in ck-tools itself as a GitHub issue on this repo. Home paths, project names, emails and tokens are scrubbed, an existing report is found first, and nothing is filed without your yes. A `PostToolUse` hook spots a crash in ck-tools' own scripts and hands it over automatically. |
| [`implement`](./skills/implement/SKILL.md) | On-the-go story implementation for any project. Writes a dated STORY.md, asks for story approval, optionally links a GitHub Issue (with project assignment), applies SOLID design and review (skipped only for trivial changes), implements the change, runs tests and lint, then asks for final approval before marking done. Project-agnostic (Go, Node, Python, Rust, Java, etc.). |
| [`review-guide`](./skills/review-guide/SKILL.md) | Review a pull request too large to read in one pass. Opens with a one-screen map: what the change does, every file tiered as read closely, skim or skip (lockfiles, generated code, snapshots), the hot spots and a time estimate. Then walks you through small dependency-ordered steps — intent, hunks, what to check, questions you should be able to answer — with `next`, `why?`, `note:` and `concern:`. Progress and notes are saved in the git directory so a review resumes across sessions; notes post to the PR only on your explicit yes. Guides the human reviewer; for an automated bug hunt use `/code-review`. |
| [`pentest`](./skills/pentest/SKILL.md) | Attack your own web app or API the way a real attacker would, then close every hole it proves. Maps the attack surface from the code, sends one `vuln-hunter` agent per OWASP class (access control/IDOR, injection, XSS, auth and sessions, secrets and crypto, SSRF, uploads and path traversal, misconfiguration/CORS/CSRF, business logic and races, vulnerable dependencies, LLM prompt injection) and runs the scanners you already have. Each finding is then proved with a safe proof of concept against a local app or a staging host you name, never production. Fixes are test-first on a `security/<date>` branch, and a fix only counts once the same exploit fails. The report and exploit details stay in a git-excluded `.ck-pentest/` folder. Never destructive, never commits. |
| [`malagasy`](./skills/malagasy/SKILL.md) | Write, check, correct and translate Malagasy (teny malagasy) for any purpose — posts, app strings, documents, lessons. Uses the open [malagasy-library](https://github.com/ckandrinirina/malagasy-library) (CC BY-SA 4.0) and real sources for doubtful words, and saves every spelling fix, yours or its own, in the dictionary at once (`ck-mg fix`), synced to GitHub on your yes. A hook reminds Claude to use it whenever Malagasy text is written into an app, so the build skills of every plugin go through it. |
| [`social`](./skills/social/SKILL.md) | Promote a product on LinkedIn, Facebook, X, Instagram and TikTok from the repo: a posting calendar per campaign, posts written per network and language (Malagasy included), a short video and cover built on real captures of your app (never a text-only or mocked-up video), publishing through your signed-in browser, a short history so nothing repeats, engagement tracking, clean-up of outdated posts and a daily preparation routine. Learns your style from every correction. Never publishes, comments or deletes without your yes for that post. Rendered videos, covers and captures are deleted automatically once a post is published; the scene file stays and rebuilds them. |
| [`demo`](./skills/demo/SKILL.md) | Record a demo video of your app and find what is broken on the way. Lists the finished features from the project's own plan (ck-code stories, ck-code-lite tasks, a ck-oneshot run, or the README and routes), plays each one in a headless browser like a person would — a moving pointer, typed keys, captions — and writes one video with a chapter per feature plus a report: `PASS`, `WARN` (JavaScript or server errors seen) or `FAIL` with the step a user would be stuck on and a screenshot. Browser apps only. Always asks afterwards whether to keep or delete the video, and again on the next run. |
| [`release-prep`](./skills/release-prep/SKILL.md) | Prepare a production release: diff source vs. target branch, summarize PRs in plain language for non-developers, update `CHANGELOG.md` with PR links, bump the version file (`package.json` / `pyproject.toml` / `Cargo.toml` / `VERSION`), and print an annotated `git tag` command. Multi-language announcement output. Never auto-commits, auto-pushes, or auto-tags. |
| [`showcase`](./skills/showcase/SKILL.md) | Analyze a product (ck-code architecture docs first, else README/manifests/codebase), then build a modern Astro presentation website themed after the app — hero, features, mobile/desktop/web platform sections, getting-started, and changelog. Packages the site as its own independent git + public GitHub repo (gitignored from the project) and saves a `showcase.config.json`, so re-running intelligently updates the site from project changes instead of rebuilding. Guides deployment to a free host (GitHub Pages, Vercel, Netlify, Cloudflare Pages) or an existing server. |
| [`understand`](./skills/understand/SKILL.md) | Understand anything quickly — a file, function or whole codebase, a spec, a diff or PR, an error, a config, a command or a concept — as a clean step-by-step guide: TL;DR first, a map, a numbered walkthrough with `file:line` references, pitfalls and self-check questions. Answers in your language (French, English or any other; `--lang` to force), with `--quick` and `--deep` depths and follow-ups like `step 2`, `simpler`, `example`, `diagram`. Read-only. |

## Install

`ck-tools` is distributed through **`ck-marketplace`**, the same marketplace
that hosts [`ck-code`](https://github.com/ckandrinirina/ck-code). Add the
marketplace once and install whichever plugins you need:

```bash
# From inside Claude Code
/plugin marketplace add ckandrinirina/ck-code
/plugin install ck-tools@ck-marketplace
```

If you already have `ck-marketplace` added (e.g. you use `ck-code`), refresh
its catalog and install:

```bash
/plugin marketplace update ck-marketplace
/plugin install ck-tools@ck-marketplace
```

For local development, point Claude Code at this directory directly via your
Claude Code plugin settings.

## Per-project opt-in

Like `ck-code`, `ck-tools` stays dormant unless a project explicitly enables it
in `.claude/settings.json`:

```json
{
  "enabledPlugins": {
    "ck-tools@ck-marketplace": true
  }
}
```

This keeps unrelated repos free of the toolkit's slash commands. To get the
[status row and weekly limit](#status-row-and-weekly-limit) in every session, enable it in `~/.claude/settings.json`
instead.

## Slash commands

| Command | What it does |
|---|---|
| `/ck-tools:spec` | Talk an idea through — problem, users, suggestions, first-version scope — and write `docs/spec.md` for `/ck-tools:architect`. Accepts an idea or notes paths. |
| `/ck-tools:bmad-guide` | Explain how BMAD (v4, v6 or v7) works, which BMAD workflow, skill or agent to run next, what a BMAD term means, where you are in the BMAD flow, or whether BMAD is installed and current. Accepts an optional task or question. |
| `/ck-tools:deliver` | Commit changes with a conventional-commit message and optionally open a PR. Accepts an optional change description. |
| `/ck-tools:dependency-upgrade` | Start or resume a dependency-upgrade cycle in the current repo (or `[repo-path]`). Use `--new` to force-start a fresh cycle even if one is open. |
| `/ck-tools:disk-clean` | Scan for reclaimable disk (worktrees, Docker, caches, Claude Code tasks and leftovers) and free the categories or tasks you select. Lists every container too: stop an idle stack or delete a loose test container by name. Finds what stopped test runs left: background checkouts, test containers, runner caches. Flag: `--root <dir>` (repeatable). |
| `/ck-tools:demo` | Record a demo video of every finished feature and report the ones that do not work. Arguments: feature, epic or task names; `--url <base URL>` when the app already runs; `--list` / `--clean` for kept demos. Recordings live in `_ck-demo/` (never committed). |
| `/ck-tools:gh-issue` | Create a GitHub Issue from a description or `--story <path>`. Flags: `--project <number>`, `--label <name>`, `--assignee <user>`. |
| `/ck-tools:report` | Report a bug in ck-tools itself as a scrubbed GitHub issue, filed after one yes. Accepts what you saw, or `--auto <signature>` from the crash hook. |
| `/ck-tools:implement` | Implement a feature, fix, or refactor in the current repo. Accepts a free-text task description and optional `--story <path>` to resume from an existing story file. |
| `/ck-tools:pentest` | Attack, prove and fix the security holes in the current repo's app. Accepts an optional local or staging URL. Flags: `--report-only`, `--fix`, `--resume`, `--class <name>`. |
| `/ck-tools:release-prep` | Prepare a release from `[source-branch]` -> `[target-branch]` (defaults `dev` -> `main`). Updates `CHANGELOG.md`, bumps the version file, prints an annotated `git tag` command and a deployment announcement. Flags: `--lang=<code>`, `--bump=<level>`, `--prerelease=<id>`, `--dry-run`. |
| `/ck-tools:review-guide` | Guided, resumable review of a large PR, branch, commit range or `--staged` diff, in small ordered steps. Flags: `--resume`, `--lang=<code>`. |
| `/ck-tools:showcase` | Analyze a product and build a modern Astro presentation website themed after the app (hero, features, platform sections, getting-started, changelog), package it as an independent gitignored GitHub repo with a saved config, then guide free deployment. Re-run to intelligently update the site from project changes. Accepts an optional product name or output directory. |
| `/ck-tools:understand` | Explain a file, codebase, spec, diff, error, config, command or concept step by step, in your language. Flags: `--quick`, `--deep`, `--lang=<code>`. |

## Status row and weekly limit

A mod (in-process hooks module, `hooks/mod/`) draws a status row and your Claude weekly plan
limit above the prompt, on one line when the terminal is wide enough and on two when it isn't:

```
⎇ main +4 −0 ↑1 ?2 │ ◆ Opus 5.5 │ ctx ▰▱▱▱▱▱ 12% │ cache 42m │ ◷ 1h05m │ 7d █████░░░ 61% ✓ safe · ~71% at reset · resets 22h57m
```

**Status row**: the git branch (`@<sha>` when detached), lines added and removed against `HEAD`,
commits ahead `↑` and behind `↓` its upstream, untracked files `?`; the model; how full the
context window is (green under 50%, amber under 80%, red after); when the prompt cache expires if nothing is sent
(`cache 42m`, amber in the last 5 minutes), then what the next prompt has to write again
(`cache cold · 120K to rewrite`); how long the session has run.
Git is read at the end of every turn and once a minute, never more than every 5 seconds. It
is the status line itself: a separate status-line script in your `statusLine` setting is no longer needed.

In Claude Desktop (and the editor and mobile apps), which set text in a proportional font, the
bars are drawn as rounded progress pills, the separators as dots and the percentages in
fixed-width digits; the terminal keeps the glyph row above.

**Weekly limit**: how much of the 7-day window you have used, whether your pace is safe or will
run out before the reset, and when it resets. Claude no longer enforces the 5-hour window, so
the band ignores it, including a reading saved by an older ck-tools.

| Verdict | Means |
|---|---|
| `✓ safe · ~49% at reset` | At the pace so far, the window ends under 85% |
| `⚠ tight · ~96% at reset` | It ends between 85% and 100% |
| `✗ out in 1d12h` | It runs out before the reset, in that long |
| `✗ limit hit` | The window is used up |
| `✓ too early to tell` | Under 5% of the window has passed and use is under 50% |

**Pace** is use divided by the share of the window that has passed: 40% used one day into the
7-day window projects to 280%, and runs out in 1d12h. The window also toasts once per threshold
(80% and 95% by default) and once when the pace will run it out before the reset, de-duplicated
across every session on the machine.

- **Everywhere**: the band shows wherever ck-tools is enabled. To see it in every session, enable
  ck-tools in `~/.claude/settings.json` instead of per project. ck-code's and ck-code-lite's
  bands draw under it.
- **Commands**, with no model turn: `/usage-pace` prints the full report; `/usage-band` hides or
  shows the weekly limit (the status row stays), remembered across sessions; `/disk-space` checks
  free disk space now.
- **Settings** (`/plugin` → ck-tools → configure): `status_row`, `usage_band` and `usage_alerts`
  turn the status row, the weekly limit and the toasts off; `usage_alert_at` sets the thresholds (`80,95`); `update_check` turns off the
  update check below.
- **Update check**: when the marketplace serves a newer ck-tools than the one loaded, one toast per
  new version and a row above the band until you update
  (`▸ ck-tools 2.5.0 is out (you have 2.3.0) · /plugin update ck-tools@ck-marketplace, then restart`).
  Checked at most every 6 hours, never for a `--plugin-dir` checkout, never under
  `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` or `CK_UPDATE_CHECK=off`. ck-code and ck-code-lite
  check themselves the same way.
- **Disk space**: once a day by default (`disk_check_every`: `hour`, `day`, `week` or `month`,
  shared by every session on the machine, kept per volume), the mod reads free space on the session's disk with
  `df` — never `du`, so it costs milliseconds. Under 20 GB free (`disk_alert_free_gb`) the band
  gets an amber `⛁ 8.2 GB free · /ck-tools:disk-clean` segment, red under a quarter of that, with
  one toast per step down; while space is short it is checked hourly, so the warning clears soon
  after a clean. Nothing is drawn while there is enough space. `/disk-space` checks now, with no
  model turn; `disk_alert` turns it all off.
- **Figures**: the plan-limit readings the status line gets, on a claude.ai Pro or Max plan, after
  the first response of a session. The last reading is kept in the plugin store, so a new session
  draws it at once, marked `(as of 12m ago)`. Off a subscription the band stays empty.

Needs Claude Code 2.1.334 or later (mods; `engines` in `plugin.json`); tested with 2.1.337. Under `--bare`, `--safe-mode` or
`disableAllHooks` the band is simply absent. `claude plugin validate .` and
`claude plugin test .` check it offline (`tests/mod/`), and CI runs both.

## Native Claude Code integration

- **`PostToolUse(Write|Edit)` hook** auto-formats files after edits (prettier / ruff / black / shfmt only when the project opts in via its own config; rustfmt / gofmt always; files outside the project are never touched; no-op when the formatter is absent) — `command`-type, zero model-token cost.
- **`references/native-commands.md`** pairs built-in commands with ck-tools skills: `/goal` for autonomous verification loops, `/code-review --fix` before a `deliver` PR, `/steward` to watch it once it is open, and an intelligent `/fast` decision table (on for small tasks, off for large refactors). `/fast` is toggled by you — a plugin cannot enable it.
- **`references/rtk.md`** — [RTK](https://github.com/ckandrinirina/rtk) is an optional third-party `PreToolUse` hook that filters command output before it reaches context. ck-tools writes the command forms it recognizes (`npm run test`, never the unfilterable `npm test` alias), never hardcodes an `rtk` prefix, and never requires the tool.

## Design principles

- **Independent skills.** Each skill is self-contained and re-callable. No
  cross-skill state.
- **Audit-trail first.** Every action that changes versions writes a snapshot
  before and after. The diff is the receipt.
- **Date-scoped cycles.** Recurring activities (e.g. dependency upgrades) live
  in dated folders so multiple cycles coexist without overwriting history.
- **Explicit confirmation.** Skills that write to remote systems (commits, PRs,
  GitHub Issues) ask before acting — no silent side-effects.
- **Repo-aware.** Skills detect the package manager, framework, and project
  conventions (via `CLAUDE.md`) before acting.

## Contributing

PRs welcome. Each new skill should:
1. Live under `skills/<skill-name>/SKILL.md` with optional `references/`.
2. Have a `name`, `description`, and `argument-hint` in YAML frontmatter.
3. Be re-callable and idempotent where possible.
4. Document its non-negotiable rules in a "RULES" section.

## License

Proprietary © 2026 ckandrinirina. All rights reserved. Free to install and use; modifying, forking for redistribution or republishing needs written permission. See [LICENSE](LICENSE). Versions released before this license remain under MIT.
