# The guide's pages

Each sheet is one `<section class="page">` of 297 × 210 mm. [guide-template.html](guide-template.html)
shows each type once, with a sample product. Take the pages that apply, in this order.

## Which pages

| Page | Comes from the spec's | Skip when | Split when |
|---|---|---|---|
| Cover — the idea in one picture | first paragraph | never | — |
| Roles — who does what | `Users and roles` | one role only: introduce the person on the cover | more than 4 roles: two rows of cards |
| Journey — numbered steps | `Key journeys`, the first one | no journey | more than 8 steps, or a second `must` journey: one page each |
| Screens — phone or desktop, per role | `Interfaces` of kind screen, with the requirements they serve | the role has no screen | more than 3 screens for a role |
| Money — who pays, who holds, who gets | requirements and data about prices, fees, refunds | nobody pays | — |
| Personal data — who sees what | `Security and privacy`, `Users and roles` | no personal data, or a single role | more than 7 rows |
| When things go wrong — one flow per case | the edge criteria (`Given <edge state>`) of `must` requirements, `Open questions` | no edge case is written | more than 4 cases |
| Remember — first version, and later | `must` requirements · `could` and `Out of scope` | never | — |

- A command-line or API product has no screens: draw its terminal in a `.desktop` frame, or skip.
- Desktop or phone comes from `Devices` in the spec; unsaid → phone for the public, desktop for staff.
- At most 14 pages. Beyond that, keep the `must` journeys and name what was left out.

## Writing

- For someone who has never seen a spec: short sentences, everyday words, the person as subject
  ("Lina pays", not "Payment is processed"). Define a word the reader may not know, or avoid it.
- A page title says the page's point with the people in it, up to 45 characters. The line under
  it adds one fact or is left out.
- A step holds a title of 2–4 words and at most 12 words of text. Cut words before cutting space.
- Every visible word is in the guide's language: mockup labels, `example` and `assumed` too.
  Malagasy → follow `/ck-tools:malagasy`.
- First names common where the product is used, one per role, the same on every page.
- An amount, date or name that is only an illustration carries `<span class="eg">example</span>`
  once per page, which covers the other illustrations on it, mockups included. A default from `Open questions` carries `<span class="assumed">assumed</span>`.
- `&nbsp;` wherever a line must not break: a number and its unit (`6&nbsp;€`), French `«&nbsp;…&nbsp;»`
  and before `! ? ; :`, and between the last word and an `eg` or `assumed` pill.
- The personal-data page shows only what the spec states: no row or column for a case it leaves out.

## Drawing

- **Colour means role.** `r1` … `r5` on an element colour it and its children; a role keeps its
  class on every page. `bad` is for problems only; the system itself is neutral (no class).
  Colour is never alone: the name is written too.
- **Characters** — `person-a`, `person-b`, `person-c`; vary `--hair` and `--skin` on the `<svg>`.
  Draw another in the same 80 × 100 box when the product has a fourth role.
- **Icons** — 24 × 24, line only, `currentColor`. Show the product's own object (a drill, a book, a
  meal) rather than a generic icon: draw the symbol, then look at it large before relying on it.
- **Mockups** — only what the spec names: 2–4 elements a screen, realistic content, no lorem.
  The text of an `.item` goes in one `<div>`, pill included, or the pill drifts to the side.
  Put a `.num` on the part a callout talks about, the same number beside the callout.
- **Arrows** — `<i data-from="id" data-to="id">`, both ends with an `id` on the same page, ids unique
  in the file. `data-label` writes a word or two over it; an `rN` class colours it;
  `data-route="wrap"` goes from the end of a row to the start of the next. The gap between two
  boxes is at least 44 px, 100 px with a label.
- **Size** — body text 17 px or more, mockups 15 px, nothing under 13 px. An A4 sheet is read at
  arm's length or on a phone.
- Flat fills and lines only: shadows, blurs and filters turn into heavy bitmaps in a PDF.
- `data-bleed` goes on an element that leaves the page or its drawing on purpose.
