# Networks — formats and how to publish

## Formats

| Network | Text | Media | Link | Hashtags | Good times (audience's local time) |
|---|---|---|---|---|---|
| LinkedIn | ≤ 3 000 chars; the first 2 lines show before "…plus", so they carry the hook | 1 video **or** up to 20 images | in the **first comment**, the post says "link in the first comment 👇" | 3–5 at the end | Tue–Thu 8–10 h |
| Facebook (profile or Page) | 40–250 chars read best; longer is fine for stories | 1 video or images | in the post is fine | 0–3 | Wed–Fri 12–14 h, 19–21 h |
| X | ≤ 280 chars per post; a thread for more, numbered `1/` | 1 video ≤ 2 min 20 s, or up to 4 images | in the last post of the thread | 1–2 | Mon–Fri 9–11 h |
| Instagram | caption ≤ 2 200 chars; the first line is the hook | Reel 1080×1920 or square post | none clickable — "link in bio" | 3–8 | Mon–Fri 11–13 h, 19–21 h |
| TikTok | caption ≤ 2 200 chars | vertical video 1080×1920 | none clickable | 3–5 | 18–22 h |

These are starting points. `STYLE.md`'s "What works" section, learned from the history,
overrides them for this user.

Each network gets its own text: never cross-post the LinkedIn text to X or Instagram as is.

## Publishing — through a browser the user is signed in to

1. **Claude in Chrome** (`mcp__claude-in-chrome__*`), when connected: the user's real Chrome,
   already signed in, and its `file_upload` tool attaches the video or image directly.
2. **The built-in browser** (`mcp__Claude_Browser__*`): it cannot choose a file from disk. Open
   the composer, open the upload dialog, reveal the file in Finder
   (`mcp__ccd_host__reveal_path`) and ask the user to pick it; continue when they say it is in.
3. **Neither**: give the user the final text, the file paths and the first comment, ready to
   paste.

Steps in a composer:
- Open the network's composer, attach the media first (most composers ask for it before the
  text), then type the text.
- **Never press Escape inside a composer** — LinkedIn and Facebook read it as "close" and offer to
  discard the draft. Close a suggestion list by typing a space instead.
- Read the composer's text back (its `[contenteditable]` element) and compare it with the
  approved file line by line before asking for the final yes.
- After posting, open the user's own activity page, find the new post, copy its URL into the
  history, then add the first comment when the network calls for one.

Activity pages, for links and engagement numbers:

| Network | Page |
|---|---|
| LinkedIn | `https://www.linkedin.com/in/me/recent-activity/all/` |
| Facebook | the profile or Page timeline |
| X | `https://x.com/<handle>` |
| Instagram | `https://www.instagram.com/<handle>/` |
| TikTok | `https://www.tiktok.com/@<handle>` |

## Official APIs (optional, later)

Facebook Pages and Instagram business accounts (Meta Graph API), LinkedIn (Community
Management API, needs an approved app) and X (paid API) can publish without a browser. Each
needs a developer app and a token the user creates themself. Never ask for, store or type a
token or password; if the user sets one up, it lives in their own environment, never in
`_ck-social/`.
