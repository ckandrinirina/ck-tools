# State — the `_ck-social/` folder

Lives at the project root (the repo whose product is being promoted), committed with it, so the
plan and the history survive machines and sessions.

```
_ck-social/
├── config.json          networks, handles, languages, campaigns, posting times, brand
├── CALENDAR.md          what is planned, one row per post
├── HISTORY.md           what was published, 2–3 lines each — read before writing anything
├── STYLE.md             rules learned from the user's corrections + what works
└── posts/
    └── 2026-12-09-derive/
        ├── post.linkedin.fr.md      one file per network × language
        ├── post.facebook.mg.md
        ├── first-comment.md
        ├── video.html               the scene, kept
        ├── video.mp4  cover.png     rendered from it, deleted once the post is published
        └── draft/                   the texts exactly as first proposed, kept to diff against
```

## config.json

```json
{
  "product": "CK Claude Plugins",
  "docs_url": "https://ckandrinirina.github.io/ck-claude-plugins/",
  "networks": {
    "linkedin": { "handle": "me", "languages": ["fr"] },
    "facebook": { "handle": "", "languages": ["mg", "fr"] },
    "x": { "handle": "", "languages": ["en"] },
    "instagram": { "handle": "", "languages": ["mg"] },
    "tiktok": { "handle": "", "languages": ["mg"] }
  },
  "timezone": "Indian/Antananarivo",
  "campaigns": [
    { "id": "app-launch", "goal": "promote the app", "status": "active", "cadence": "2/week" },
    { "id": "malagasy-learning", "goal": "teach Malagasy", "status": "planned", "cadence": "3/week" }
  ],
  "brand": null,
  "schedule": { "time": "08:00", "task": "" }
}
```

`handle` empty means "not set up yet": skip that network and say so once.

## CALENDAR.md

```markdown
| Date | Campaign | Network | Lang | Topic | Status | Folder |
|---|---|---|---|---|---|---|
| 2026-12-09 | app-launch | linkedin | fr | Pourquoi j'ai construit ça | published | posts/2026-12-09-derive |
| 2026-12-12 | app-launch | linkedin | fr | De l'idée à l'app | needs-input | posts/2026-12-12-idee-app |
```

Status: `idea` → `drafted` → `needs-input` (missing real numbers or screenshots) → `ready`
(approved text and media) → `published` | `skipped`.

## HISTORY.md

Newest first. Never more than 3 lines a post — it is read in full before every new draft.

```markdown
## 2026-12-09 · LinkedIn · fr · app-launch
"Pourquoi j'ai construit ça" — AI code that passed tests but ignored the architecture; drift; 4-step method. Video 36 s.
https://www.linkedin.com/feed/update/urn:li:activity:… · 12-11: 1 840 views, 34 reactions, 9 comments
```

A deleted post keeps its entry with `· deleted YYYY-MM-DD (reason)` appended, so it is never
proposed again.

## STYLE.md

```markdown
# Style — learned

## Rules (from corrections)
- 2026-12-10 · fr · Never "solution révolutionnaire" — the user removes hype words.
- 2026-12-14 · mg · Keep product names (Claude Code, plugin names) as is inside Malagasy text.

## What works (from engagement)
- Personal stories outperform feature lists on LinkedIn (3× reactions).
- Tue 08:30 beats Thu 17:00 for this audience.
```

A rule is one line: date, language, the rule, the evidence. Merge duplicates; when a newer rule
contradicts an older one, the newer one wins and the older is deleted.
