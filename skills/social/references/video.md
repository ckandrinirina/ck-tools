# Mini video and cover — the scene contract

One HTML file per post, `video.html`, rendered by `ck-social-render`. Start from
`scene-template.html` (this folder): copy it into the post folder, keep its `<style>`, `<script>`,
`.brand` and `.progress`, and replace the `<section class="scene">` blocks.

## Contract

- `window.DURATION` — total seconds. `window.render(t)` draws the frame at `t`.
- Loaded with `?capture` it does not animate itself; the renderer calls `render(t)` per frame.
- A scene is `<section class="scene" data-in="S" data-out="E">`; the last one adds `data-hold="1"`
  so it stays on screen to the end.
- Each element that fades in has `class="el" data-d="D"` — seconds after its scene starts.
- **First frame is the thumbnail.** The first scene's main elements use `data-d="-1"`, so frame 0
  already shows them. Networks pick frame 0 when no cover is uploaded; a fade-in from black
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
- Scene order follows the post: hook (the tension) → twist → the idea → proof or method →
  the one-line takeaway → the question or call to action.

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

The cover is the frame that carries the post's one-line takeaway (`--at` a time inside that
scene, after its elements have faded in). Check it and a few video frames before showing the
user: extract frames with `ffmpeg -y -ss <t> -i video.mp4 -frames:v 1 frame.png` into the post
folder and read them, overwriting the same `frame.png` each time.

## Nothing rendered is kept

A re-render overwrites `video.mp4` and `cover.png` in place — never write `video-2.mp4` or a
dated copy. The renderer removes its own frame folder however the run ends. After the post is
published on its last planned network, `ck-social-render clean <post folder>` deletes
`video.mp4`, `cover.png` and `frame*.png` (SKILL.md Phase 4 step 6); `video.html` is the
source and stays. `/ck-tools:disk-clean` lists any that were missed as `social-media`.

## Brand

The template's colours are the default brand. When the project has its own (a `brand` block in
`_ck-social/config.json`), change only the `:root` custom properties and the `.brand` text.
