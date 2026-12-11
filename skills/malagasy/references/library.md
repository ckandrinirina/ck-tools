# The Malagasy library — layout, row formats, sources

Public repo `ckandrinirina/malagasy-library`, license **CC BY-SA 4.0**. Local copy at
`ck-mg path` (default `~/.ck/malagasy-library`).

```
malagasy-library/
├── README.md  LICENSE  CONTRIBUTING.md
├── dictionary/
│   ├── general.tsv          everyday words and the forms to prefer
│   ├── tech.tsv             software, web, AI, devices
│   └── <domain>.tsv         one file per domain when ≥ 20 terms share one (music, church, school…)
├── rules/
│   ├── spelling.md          orthography: official spelling, word joining, hyphens, capitals
│   ├── grammar.md           verb voices, word order, particles
│   ├── style.md             register, natural phrasing, what reads as translated
│   └── loanwords.md         when to keep a foreign word, when to adapt it, how to spell it
└── corrections/
    └── 2026-12.tsv          every before → after the user made, raw — the evidence rules come from
```

## dictionary/*.tsv

Tab-separated, one header row, one term per row:

| Column | Content |
|---|---|
| `mg` | the Malagasy term, in official spelling |
| `en` / `fr` | the English and French meaning (either may be empty) |
| `domain` | `general`, `tech`, `church`, … |
| `note` | when to use it, the form to avoid (`not: …`), dialect (`dialect: Sakalava`) |
| `source` | a URL, `user` (the user's own correction), or `usage` (common use, seen in ≥ 2 sources) |
| `status` | `verified` (a reference dictionary confirms it), `learned` (the user's choice), `proposed` (seen, not yet confirmed) |
| `added` | `YYYY-MM-DD` |

Rows come from `ck-mg fix` (a misspelling: the row is added, or corrected in place, with the
wrong form under `not:`) and `ck-mg add-term` (a new term), never by hand-appending, so tabs and
the header stay right. Upgrade a row's status by editing it in place.

## rules/*.md

One rule per bullet, each with a wrong → right example and its evidence:

```markdown
- <The rule in one sentence.> ✗ "<the wrong form>" → ✓ "<the right form>".
  (corrections 2026-12, 3×)
```

A rule needs either a reference source or the same correction seen 3 times in `corrections/`.
One correction alone stays in `corrections/` until it repeats. This is for rules only: a
misspelled word enters the dictionary the first time.

## Sources for checking

| Source | Use | License — what may go into the library |
|---|---|---|
| mg.wikipedia.org | real usage, topic vocabulary | CC BY-SA — compatible; still write rows in your own words with the URL |
| mg.wiktionary.org | definitions, forms | CC BY-SA — compatible, same |
| tenymalagasy.org (Malagasy Dictionary and Encyclopedia of Madagascar) | meanings, examples, dialect forms | copyrighted — record only the fact (term ↔ meaning) in your own words + the URL; never copy definitions or examples |
| Rakibolana / Firaketana and other published dictionaries | reference for `verified` | copyrighted — fact + citation only |
| News sites, the Malagasy Bible, government texts | how people actually write | facts and short phrases only, never passages |

When sources disagree, keep the official standard form as the default and note the variant
with its region. When web search finds nothing reliable, say so and mark the row `proposed`.
