# Native Claude Code commands — when to reach for them

These are **built-in Claude Code commands** (not ck-tools skills). ck-tools skills can
recommend them, but cannot toggle them for you — you type them. Use this map to pair
ck-tools' utility skills with Claude Code's native power.

## `/goal` — autonomous, criteria-driven completion (CC ≥ 2.1.139)

`/goal` sets a verifiable completion condition and keeps Claude working across turns
until a fast/cheap verifier model confirms it holds — no manual re-prompting.

| ck-tools skill | Suggested `/goal` |
|---|---|
| `implement` verification loop | `/goal "the build passes and all tests are green"` |
| `dependency-upgrade` phase | `/goal "the upgraded phase installs cleanly, builds, and tests pass with no new CVEs"` |

Token note: the verifier runs on a cheap model, so `/goal` is *cheaper* than re-prompting
each turn yourself. One goal per session, up to 8,000 characters (CC ≥ 2.1.354); run `/goal` with
no argument to see turns/tokens spent.

## `/fast` — faster Opus output (user toggle only)

`/fast` (or `"fastMode": true` in `~/.claude/settings.json`) routes through a faster
serving path — same Opus model, quicker output. Opus 5.6 runs fast only where your provider serves it fast:
elsewhere a new session with fast mode on stays on Opus 5.5 until you pick Opus 5.6 in `/model`
(CC ≥ 2.1.354). **A plugin
cannot enable it for you.**

| Situation | `/fast`? |
|---|---|
| Small / mechanical: simple `implement` task, a focused `deliver` commit, a single `gh-issue` | ✅ **On** — deliberation not needed |
| Big / complex: large refactor, framework-major `dependency-upgrade`, multi-PR `release-prep` | 🧠 **Off** — keep full reasoning |

The skill-side lever that *is* automatic is `effort:` frontmatter — every ck-tools skill sets
it (`low` for `bmad-guide`, `gh-issue`; `medium` for `deliver`, `release-prep`,
`dependency-upgrade`; `high` for `implement`, `showcase`), and `implement` additionally scales
on `${CLAUDE_EFFORT}`. `bmad-guide` also pins `model: haiku` with `context: fork`, so a
read-only orientation costs a cheap model regardless of your session model. Neither lever can
reach `/fast`, which is a serving path, not a model.

## `/code-review` — the review pass before `deliver`

`/code-review` (alias `/review`) reviews the current diff, or a PR by number, and takes an
**effort level**: `low`/`medium` return fewer high-confidence findings, `high`/`max` widen
coverage, and `ultra` runs a deep multi-agent review in the cloud. With no level it reuses the
last one you typed. `--fix` applies findings to the working tree; `--comment` posts them inline
on the PR.
Below `max`, on Opus 5.5 and later and on Fable, it looks for missed bugs and hides minor and
pre-existing findings: `--include-nits` and `--include-pre-existing` bring them back. A finding is
labelled when it is about security or your `REVIEW.md`; any finding with no label is important.
`--stack` reviews a stacked branch and the branches under it in one run (CC ≥ 2.1.352).

| ck-tools moment | Suggested call |
|---|---|
| before `deliver` opens a PR on a focused change | `/code-review low --fix` |
| before `release-prep` cuts a production release | `/code-review high` |
| a `dependency-upgrade` phase touching many files | `/code-review ultra` |

## `/steward` — watch the PR `deliver` opened (CC ≥ 2.1.330, terminal)

`deliver` stops once the PR is open. `/steward` takes over from there: in this session it fixes
failing checks, merges the base branch on a conflict and answers review comments, pushing each
fix, until the PR is merged or closed. It never merges, but GitHub auto-merge would merge the PR the moment the watch turns it green, so
**keep auto-merge off**: every merge stays the person's decision. It starts only from a line you type,
never from a skill. In the desktop app, turn on the PR's **Auto-fix** instead.

Reach for `/steward`, never the built-in `/ship`, after `deliver`. `/ship` commits *every*
uncommitted file with no confirmation, including the secrets and churn `deliver` left
unstaged. `/steward`'s own fix commits follow Claude Code's attribution setting, not
`deliver`'s no-AI-references rule. To keep them clean, set
`"attribution": { "commit": "", "pr": "" }` in `~/.claude/settings.json`.

## RTK — a third-party hook that shrinks command output

Not a Claude Code built-in, but it plugs into one. [RTK](https://github.com/ckandrinirina/rtk)
registers a `PreToolUse` hook on `Bash` that filters command output before it reaches
context — a full test suite comes back as its failures alone. Install with `rtk init`;
check savings with `rtk gain`.

ck-tools emits command forms the hook recognizes (`npm run test`, not `npm test`), so the
savings need no configuration on the skill side. Full contract and the reason a skill must
**never** hardcode an `rtk` prefix: [`rtk.md`](rtk.md).

## Other native commands worth pairing

- **`/context`** — visual context-usage grid; run it before a long `implement` or `dependency-upgrade`.
- **`/rewind`** — roll code+conversation back to a checkpoint before a risky change.
- **`/effort`** — your baseline level, saved **per model**. Opus 5.6 and Sonnet 5.6 start at
  `medium`: a level saved for 5.5 does not carry over (CC ≥ 2.1.354). Shift+Up/Down sets it. A skill's own `effort:`
  frontmatter still overrides it for that turn.
- **`/loop`** — re-run a prompt or slash command on an interval (or self-paced); useful for
  watching a long `dependency-upgrade` cycle settle. A skill that declares `allowed-tools` or
  hooks asks at each scheduled run: add `"Skill(<plugin>:<skill>)"` to `permissions.allow` to let
  it run unattended (Claude Code ≥ 2.1.325).
