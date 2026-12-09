# The scenario file

Read by `demo` in Phase 3. One JSON file, played by `ck-demo run`.

```json
{
  "title": "Invoice app",
  "base": "http://localhost:3000",
  "features": [
    {
      "id": "02-03",
      "name": "Create an invoice",
      "description": "Fill the form, save, see it in the list",
      "steps": [
        { "goto": "/invoices" },
        { "caption": "A new invoice starts from the list" },
        { "click": "text=New invoice" },
        { "fill": "label=Customer", "value": "Demo User" },
        { "fill": "label=Amount", "value": "120" },
        { "select": "label=Currency", "value": "EUR" },
        { "click": "text=Save", "note": "Saving returns to the list" },
        { "expectUrl": "/invoices" },
        { "expectText": "Demo User" }
      ]
    }
  ]
}
```

Top level: `title`, `base`, `features`; optional `size` (`"1280x720"`), `pace` (`1`; `1.5` is
slower), `timeout` (ms a step waits, default `6000`). A feature: `id` (the story or task id),
`name` (shown on its title card), optional `description`, `steps`.

## Steps — one action key each

| Step | Does | Fails when |
|---|---|---|
| `{"goto": "/path"}` | opens a page (relative to `base`) | it does not load |
| `{"click": sel}` | moves the pointer there and clicks | not on screen, disabled, or covered by another element |
| `{"fill": sel, "value": "text"}` | clicks the field, replaces its content, types key by key | not a field, or the field does not show what was typed |
| `{"select": sel, "value": "option"}` | picks an option of a `<select>` by its text or value | no such option |
| `{"press": "Enter"}` | a key: `Enter`, `Tab`, `Escape`, `Backspace`, `Delete`, `Space`, the arrows, or one character | — |
| `{"hover": sel}` | moves the pointer there | not on screen |
| `{"scroll": 400}` or `{"scroll": sel}` | scrolls by pixels, or until the element is centred | not on screen |
| `{"wait": 800}` | waits (ms) — for an animation only, never in place of an `expect` | — |
| `{"caption": "text"}` | shows a sentence at the bottom, long enough to read | — |
| `{"expect": sel}` | the element shows up | it never does |
| `{"expectText": "text"}` | the page shows that text | it never does |
| `{"expectNot": sel}` | the element goes away | it is still there |
| `{"expectUrl": "/part"}` | the address contains it | it never does |

Any step may carry `"note": "text"` (a caption shown during that step) and `"timeout": ms`.

## Selectors

- `text=Save` — a button, link, tab or menu item showing that text (exact first, then
  containing; case and spacing ignored), else any element showing it. The default choice: it is
  what a person looks for.
- `label=Email` — a field by its label, placeholder, `aria-label` or `name`.
- anything else is CSS (`#total`, `[data-testid=row]`, `nav a[href="/settings"]`). Use it when
  two controls share a text.

Only visible elements match. A custom drop-down (not a `<select>`) is two clicks: its trigger,
then `text=<option>`.

## Writing a good chapter

- Start every feature with a `goto`: a chapter must not depend on the one before, since a
  failed chapter stops where it failed and the next one starts fresh.
- After every action that should change something, say what must then be true with an
  `expect…` step. A click with no expectation after it proves nothing.
- End on the acceptance criterion a user would name ("the invoice is in the list"), not on an
  implementation detail.
- One or two captions per chapter, in the user's language, saying what is being shown.
- 4 to 10 steps per chapter. A longer one is two features.
- A feature behind sign-in begins with the sign-in steps (or one first chapter signs in and
  the cookie carries: the browser is the same for the whole run).
