---
name: malagasy
description: Use whenever Malagasy (teny malagasy) is written, checked, corrected or translated — app labels, messages and locale files (mg.json) included — before that text ships, and when a spelling fix should be remembered, a word looked up, or the open Malagasy library synced.
argument-hint: "[check <text|file> | translate <text|file> | learn | term <word> | sync]"
effort: high
---

# Malagasy — Write It Right, Remember Every Fix, Keep It Open

Makes Malagasy text correct and natural, checks doubtful words against real sources, and turns
every correction the user makes into a dictionary entry or a rule in an open library on GitHub,
so the knowledge grows with use and is never lost. Any skill or task that handles Malagasy uses
it the same way: **no Malagasy text reaches an app, a post or a document without Phases 1–2.**

`ck-mg` (this plugin's `bin/`) reads and writes the library. `references/library.md` holds its
layout, row formats and which sources may be copied from.

## INPUT

`$ARGUMENTS`:
- `check <text|file>…` (or empty with Malagasy text in the conversation) → Phases 1–2. A locale
  or source file → [App text](#app-text)
- `translate <text|file>` → Phases 1–2, writing Malagasy from the source first
- `learn` → Phase 3 on every correction made in this conversation
- `term <word>` → `ck-mg lookup`, then Phase 2 step 3 for that word
- `sync` → Phase 4

## PHASE 1: LOAD THE LIBRARY

```bash
ck-mg sync
```

Read `rules/*.md` in full (they are short). Look up each content word of the text that you are
not sure of with `ck-mg lookup` — one call with several words. A `learned` or `verified` row is
the user's or a reference's decision: follow it over your own preference.

## PHASE 2: CHECK AND IMPROVE

1. **Correct**: spelling (official orthography), word joining, verb voice and tense, particles,
   agreement of the sentence with its subject.
2. **Make it natural**: rewrite phrasing that reads as translated word for word from French or
   English; keep the register the text needs (formal, church, everyday, young audience).
3. **Doubtful words**: when a word or a tech term is not in the library and you are not certain,
   search (WebSearch, standard mode; several words in one turn) in the sources of
   `library.md`. Choose the form the sources support, and say which source.
4. **Loanwords**: product and brand names stay as they are; follow `rules/loanwords.md` for the
   rest.
5. **Save every spelling fix** — the ones you made and the ones the user made, at once, without
   asking: [Phase 3](#phase-3-save-every-fix-in-the-dictionary) steps 1–2.
6. **Report**: return the corrected text, then a short table — original, correction, why, saved
   in — for every change. Never silently change the meaning; when the source text is ambiguous, ask.

### App text

For labels, messages and locale files, called by a build or after one:

- Read the file beside its source language (`en.json`, `fr.json`): a key's meaning comes from
  there and from the screen that shows it, never from the Malagasy alone.
- Change values only. Keys, placeholders (`{name}`, `%s`, `{{count}}`), plural forms, HTML tags,
  escapes and the file's format stay exactly as they are.
- One term per concept in the whole app: look the concept up in `dictionary/tech.tsv` and in the
  app's other Malagasy strings before choosing a word.
- A button is short and a verb (`Hiditra`, `Tehirizo`); never longer than its space allows.
- Write the corrections into the file, then run the project's test that covers it, if one
  asserts the text. A text the user dictated word for word is kept: name the doubt instead.
- Delegated or unattended: never ask. Take the best-sourced form and list the doubts in the report.

## PHASE 3: SAVE EVERY FIX IN THE DICTIONARY

Runs on every correction, whoever made it: the user editing text you wrote, the user asking for a
spelling check, or your own correction in Phase 2. **A spelling fix is not finished until
`ck-mg fix` has printed `added` or `updated` for it.**

1. **A misspelled word or term** → one call per word, its dictionary form on both sides:

   ```bash
   ck-mg fix "fampiarana" "fampiharana" "missing h" tech "app" "application" tech
   ```

   It logs the correction and writes the right spelling to `dictionary/`, with `not: <wrong>` in
   the note, or corrects the entry that is already there. The last argument is the source:
   nothing when the user made or confirmed the fix (`learned`), else the URL that proves it.
   `nothing written; ask the user` → a reference dictionary disagrees: show both and ask.
2. **A choice between two correct words** → `ck-mg add-term <file> "<mg>" "<en>" "<fr>" <domain>
   "<when to prefer it>" user` (`<file>` per `library.md`). Never `fix`: the other word is not wrong.
3. **Grammar, word order, tense or a whole sentence** → `ck-mg log "<before>" "<after>" "<why>"`,
   plus step 1 for each misspelled word in it.
4. When `corrections/` shows the same kind of fix 3 times, write the rule into the right
   `rules/*.md` with its example and evidence.
5. Say in one line what was saved: `Saved: fampiharana (not: fampiarana) → tech.tsv`.

## PHASE 4: SYNC

```bash
ck-mg pending
```

Show what is new (term rows, rules, number of corrections). The library is public: **push only
after the user's yes for this batch**, then:

```bash
ck-mg push "learn: 4 tech terms, 1 word-order rule"
```

Push at the end of a session that learned something, never per word. A push that fails on a
conflict → `ck-mg sync`, re-check the rows, and ask again.

## RULES

- **Never copy definitions, examples or passages from a copyrighted source into the library** — record the fact in your own words with its URL; the library is CC BY-SA and must stay clean.
- **Never push to the public library without the user's yes for that batch.**
- **Never put personal data in the library** — no names, private messages, account details or whole posts; only words, short phrases and rules.
- **Never mark a row `verified` without a reference source** — the user's own choice is `learned`.
- **Never override a `learned` or `verified` row with your own preference** — raise a doubt to the user instead.
- **Never leave a spelling fix only in the text** — `ck-mg fix` saves it in the same turn; saving is local and needs no yes, pushing does.
- **Never save an inflected form as the misspelling of another** (`manoratra` → `nanoratra` is a tense, not a spelling) — that is a `log`.
- **Never present a guess as fact** — when sources are missing or disagree, say so.
