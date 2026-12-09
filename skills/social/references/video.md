# Mini video and cover — the scene contract

One HTML file per post, `video.html`, rendered by `ck-social-render`. Start from
`scene-template.html` (this folder): copy it into the post folder, keep its `<style>`, `<script>`,
`.brand` and `.progress`, and replace the `<section class="scene">` blocks.

## Real captures — the product shown, not described

A product post is proof of work: the viewer sees the real app doing the thing the post claims.
Text alone is a claim. Before any scene is written, capture the screens the post talks about
into `<post folder>/captures/`, one PNG per screen, named for what it shows (`plan.png`).

| Source | How |
|---|---|
| A page that loads at a URL — the running app (`localhost`), the live site, docs | `ck-social-render shot http://localhost:3000/plans _ck-social/posts/2026-12-09-derive/captures/plan.png` — `--size 1440x900` (desktop, default) or `390x844` (phone), `--wait 2000` for a slow screen |
| A screen behind sign-in, a click flow, or state the URL cannot reach | `/ck-tools:demo` records the flow; take the frame at the moment shown: `ffmpeg -y -ss 12 -i _ck-demo/2026-12-09-0900/demo.mp4 -frames:v 1 _ck-social/posts/2026-12-09-derive/captures/plan.png` |
| A CLI or a desktop app, or nothing above reaches it | ask the user for the screenshots, saved into `captures/` under the names you give |

- Capture real data the user is fine showing — never another person's name, email or account,
  never a token, key or password on screen. Crop or pick another screen instead.
- Never redraw, mock or recreate a UI in HTML or SVG, and never use a stock or generated image
  as the product: a capture is the screenshot as the product renders it.
- Read every capture before using it: it must show what the scene's caption says.

**Shape of the video.** At least half the scenes, and the first one, show a capture. Text
scenes are for the hook line, the takeaway and the question only. A capture scene is
`<section class="scene tight">` with a `.kicker` above, the `.shot` window, and ≤ 12 words of
`.caption` under it:

- `.zoom` with `data-zoom="1 1.35" data-focus="30% 35%"` — a slow zoom over the scene toward the
  part of the screen the caption names (focus is a `transform-origin`).
- `.hl.dot` with `data-t` and `left/top/width/height` in % of the capture — a box that pops in
  around that part and dims the rest. One per scene.

## Contract

- `window.DURATION` — total seconds. `window.render(t)` draws the frame at `t`.
- Loaded with `?capture` it does not animate itself; the renderer calls `render(t)` per frame.
- A scene is `<section class="scene" data-in="S" data-out="E">`; the last one adds `data-hold="1"`
  so it stays on screen to the end.
- Each element that fades in has `class="el" data-d="D"` — seconds after its scene starts.
- **First frame is the thumbnail.** The first scene's main elements use `data-d="-1"`, so frame 0
  already shows them — the hook line over a real capture, never text on a blank tile. Networks pick frame 0 when no cover is uploaded; a fade-in from black
  leaves an empty dark tile in the feed.
- SVG lines that draw themselves: `data-draw="D" data-len="L" stroke-dasharray="L"`. Dots or
  labels that pop in: `class="dot" data-t="D"`.

## Pacing

| Length | Use |
|---|---|
| 15–25 s | X, Instagram Reels, TikTok — 3 to 5 scenes |
| 25–40 s | LinkedIn, Facebook — 5 to 7 scenes |

- One idea per scene, 4–7 s each; a scene with a list gets ~1 s per item.
- Most viewers watch muted: every line of the story is on screen, never only in a voice-over.
- Text ≥ 40 px for body lines at 1080 px wide; ≤ 12 words on screen at once.
- Scene order follows the post: hook over a capture → the problem → the product doing it, one
  capture per step → the one-line takeaway → the question or call to action.

## Sizes

| Network | `--size` |
|---|---|
| LinkedIn, Facebook, X | `1080x1080` |
| Instagram Reels, TikTok, Facebook/Instagram Stories | `1080x1920` — set `html, body, #stage` to the same size and move the content up from the bottom 300 px, which the app's own buttons cover |

## Render

```bash
ck-social-render mp4 _ck-social/posts/2026-12-09-derive/video.html _ck-social/posts/2026-12-09-derive/video.mp4
ck-social-render png _ck-social/posts/2026-12-09-derive/video.html _ck-social/posts/2026-12-09-derive/cover.png --at 27
```

The cover is the frame that carries a capture with the post's one-line takeaway (`--at` a time inside that
scene, after its elements have faded in). Check it and a few video frames before showing the
user: extract frames with `ffmpeg -y -ss <t> -i video.mp4 -frames:v 1 frame.png` into the post
folder and read them, overwriting the same `frame.png` each time.

## Nothing rendered is kept

A re-render overwrites `video.mp4` and `cover.png` in place — never write `video-2.mp4` or a
dated copy. The renderer removes its own frame folder however the run ends. After the post is
published on its last planned network, `ck-social-render clean <post folder>` deletes
`video.mp4`, `cover.png`, `frame*.png` and `captures/` (SKILL.md Phase 4 step 6); `video.html`
is the source and stays. `/ck-tools:disk-clean` lists any that were missed as `social-media`.

## Brand

The template's colours are the default brand. When the project has its own (a `brand` block in
`_ck-social/config.json`), change only the `:root` custom properties and the `.brand` text.
