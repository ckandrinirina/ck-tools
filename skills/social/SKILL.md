---
name: social
description: Use when the user wants to promote a product or share content on LinkedIn, Facebook, X, Instagram or TikTok — planning posts, writing one in any language, making its video or cover, publishing, tracking, removing old posts, or a daily routine.
argument-hint: "[plan | write <topic> | video <post> | publish <post> | track | clean | schedule]"
effort: high
---

# Social — Plan, Write, Film, Publish, Remember

Runs a product's social media from the repo: a calendar of posts per campaign, each post written
per network and language, a short video and cover built on real captures of the product, published through a
browser the user is signed in to, and a short history so nothing is repeated. Every correction
the user makes becomes a style rule; Malagasy corrections also go to the open Malagasy library.

References (read the one the active phase points to):
- `references/state.md` — the `_ck-social/` folder: config, calendar, history, style
- `references/networks.md` — formats per network, best times, publishing steps per browser
- `references/video.md` — real captures, the scene contract, pacing, sizes, `ck-social-render`
- `references/scene-template.html` — the starting scene file

## INPUT

`$ARGUMENTS`:
- empty → **TODAY**: the next post due (Phase 2 on it, then 3, then 4)
- `plan [campaign]` → Phase 1 · `write <topic>` → Phase 2 · `video <post folder>` → Phase 3
- `publish <post folder>` → Phase 4 · `track` → Phase 5 · `clean` → Phase 6 · `schedule` → Phase 7

## PHASE 0: LOAD

```bash
git rev-parse --show-toplevel 2>/dev/null
ls _ck-social 2>/dev/null
```

- No `_ck-social/` → create it from `references/state.md`. Ask once, in one question: which
  networks and handles, which languages per network, and the campaigns (default: promote the
  product first). Read the README and docs for the product's facts.
- Read `HISTORY.md` and `STYLE.md` in full, and `CALENDAR.md`. They decide everything below.
- Any post in Malagasy (`mg`) → also load the `malagasy` skill (`/ck-tools:malagasy`) and sync
  its library first (`ck-mg sync`).

## PHASE 1: PLAN

1. For each active campaign, list the next 2 weeks of posts in `CALENDAR.md`: date at a good
   time for that network (`networks.md`, overridden by STYLE.md "What works"), topic, network,
   language, status `idea`.
2. Topics come from the product's real facts and from what the history shows works. Never plan
   a topic already in `HISTORY.md` unless it is a deliberate follow-up, named as one.
3. Mix the kinds: personal story, concrete use case with real numbers, behind the scenes, a
   question or poll, a lesson learned. Never two feature lists in a row.
4. Show the plan as one table and wait for the user's changes before writing any post.

## PHASE 2: WRITE

1. Create `posts/<date>-<slug>/`. Write one `post.<network>.<lang>.md` per target, each adapted
   to its network (`networks.md`): hook in the first two lines, one idea, a closing question.
2. Apply every rule in `STYLE.md`. Use only facts that are true of the product; a number you do
   not have is a `[bracket]` for the user to fill, and the post's status is `needs-input`.
3. Malagasy text → run it through the `malagasy` skill's check before showing it.
4. Copy each file into `draft/` unchanged — the record of what was first proposed.
5. Show the texts. When the user edits one (in chat or in the file), apply it, then **learn**:
   - diff the final text against `draft/`; for each change that is a reusable preference, add
     one line to `STYLE.md` (format in `state.md`); a one-off fact change is not a rule;
   - each Malagasy correction → Phase 3 of the `malagasy` skill: `ck-mg fix` puts a misspelled
     word in the dictionary, `ck-mg log` keeps a grammar fix, `ck-mg add-term` a term choice.
6. Status `ready` when the text is approved and no `[bracket]` is left.

## PHASE 3: VIDEO AND COVER

Follow `references/video.md`:

1. **Capture first.** List the screens the post's claims need, then capture each from the real
   product into `captures/` ("Real captures"). Read every capture. A screen you cannot reach →
   ask the user for it; the post stays `needs-input` until it is in.
2. Copy `scene-template.html` to the post's `video.html` and write the scenes from the approved
   text around the captures — the first scene and at least half of them show one.
3. Render, then read the cover and 4–6 frames spread over the video before showing them.
   Square for LinkedIn, Facebook and X; vertical for Reels and TikTok.

```bash
ck-social-render shot http://localhost:3000/plans _ck-social/posts/2026-12-09-derive/captures/plan.png
ck-social-render mp4 _ck-social/posts/2026-12-09-derive/video.html _ck-social/posts/2026-12-09-derive/video.mp4
ck-social-render png _ck-social/posts/2026-12-09-derive/video.html _ck-social/posts/2026-12-09-derive/cover.png --at 27
```

## PHASE 4: PUBLISH

1. Pick the browser per `networks.md` (Claude in Chrome first, built-in browser with the user
   choosing the file, else hand over the text and files).
2. Fill the composer: media first, then the approved text. Read the text back from the composer
   and compare it line by line with the approved file.
3. **Stop and ask**: show the network, the account, the audience, the media and the text's first
   line, and wait for an explicit yes. A yes covers this one post on this one network only.
4. Post. Open the activity page, find the post, copy its URL. Add the first comment when the
   network calls for one (its text is in `first-comment.md`, approved with the post).
5. Record: prepend the entry to `HISTORY.md` (≤ 3 lines), set the calendar row `published`.
6. **Free the media, unasked.** Once every calendar row of this post folder is `published` or
   `skipped`, delete what the render wrote — it is rebuilt from `video.html` in one call, and
   left alone it is a megabyte or more per post for ever:

   ```bash
   ck-social-render clean _ck-social/posts/2026-12-09-derive
   ```

   Say `media removed, <n> KB` in one line. A post still waiting for another network keeps its
   media until that one is published.

## PHASE 5: TRACK

For posts published 2–30 days ago, open each post and read its views, reactions and comments
(read only — never like, reply or follow). Add them to the post's `HISTORY.md` line. When a
pattern holds over 3+ posts (a kind of topic, a day, a time, a length), write it to STYLE.md
"What works". List comments that ask a question, so the user can answer them.

## PHASE 6: CLEAN

1. Propose candidates from `HISTORY.md`: posts that state something no longer true (an old
   version, a removed feature, a changed price or license), duplicates, and posts the user marks.
   Low engagement alone is never a reason.
2. Show each candidate: date, network, first line, why. The user picks; nothing is preselected.
3. Delete each picked post in the browser **only after a yes for that post**, naming it again
   right before the click: deleting cannot be undone. Record `· deleted <date> (<reason>)`.

## PHASE 7: SCHEDULE

Create a local scheduled task (`mcp__scheduled-tasks__create_scheduled_task`, loaded via
ToolSearch) that runs `/ck-tools:social` in this project every morning at `config.schedule.time`
in the user's timezone. It prepares the day's post, renders its media and notifies the user;
it never publishes. Store the task id in `config.schedule.task`. `schedule off` deletes it.

## RULES

- **Never publish, comment, or delete a post on a network without the user's explicit yes for that exact post** — a scheduled run, a calendar entry or an earlier yes is not one.
- **Never invent a number, quote, customer or result** — a missing fact is a `[bracket]` and the post waits.
- **Never write a post without reading `HISTORY.md` and `STYLE.md` first** — they are the memory that stops repeats and repeated mistakes.
- **Never type a password, token or verification code** — signing in is the user's; a signed-out network is skipped and named.
- **Never make a text-only video for a product post, and never redraw or mock the product's UI** — the video shows real captures (Phase 3); a post with no capture waits as `needs-input`.
- **Never keep rendered media after its post is published** — `ck-social-render clean` (Phase 4 step 6) runs unasked; captures included; only `video.html` and the texts stay.
- **Never press Escape in a composer** — it opens the discard dialog.
- **Never like, follow, reply to or message anyone** — this skill publishes the user's own posts only.
- **Never put personal data from the user's accounts into the Malagasy library** — only words, phrases and rules.
