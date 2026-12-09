# docs/spec.md — template and rules

Shared by `/ck-tools:spec` (writes it through a conversation) and `/ck-tools:architect` (writes
it from sources, or takes it as settled input). One template, so either skill's spec feeds the other.

The product spec: **what** to build and how to tell it works. No stack, no file paths — those
live in `docs/architecture.md`. Written so a digest reader extracts it line by line: one
requirement per line, one entity per row, one interface per row, exact names and types.

## Rules

- **Requirement IDs** — `R-01`, `R-02`, … in order, never reused or renumbered on a later edit
  (a removed one stays as `~~R-07~~ removed — <why>`). Grouped under a feature heading.
- **Priority** — `must` (the first version is useless without it), `should` (expected, can
  slip), `could` (later). The first version is every `must`; at most a third of the
  requirements are `must` in a large spec — more means the scope question was not settled.
- **One observable outcome per requirement** — what a user or caller sees, not how code does
  it. "The cart total updates when a quantity changes", never "Use a reducer".
- **Acceptance criteria** — every `must` and `should` has at least one, written
  `Given … when … then …` with concrete values (`Given a cart of 2 × 45 €, when the code SAVE10
  is applied, then the total is 81 €`). Each names the edge or error case that matters (an empty
  list, a limit reached, a refused role).
- **Entities** — every noun a requirement stores or shows. Fields with a type and whether
  required; relations with cardinality. Types are plain: `string`, `int`, `decimal(10,2)`,
  `bool`, `datetime`, `enum(a|b|c)`, `id → Entity`.
- **Interfaces** — every screen, endpoint, command or event a requirement implies, each tied to
  the requirement IDs it serves. Endpoint shapes go in the architecture's contracts; here a
  screen or command is named with its purpose and its inputs → outputs in one line.
- **Numbers, not adjectives** — "fast" → `p95 < 300 ms for 100 concurrent users`; "secure" →
  the concrete rule; "many" → a figure.
- **Out of scope** is written, so a builder never adds it.
- **Open questions** carry a recommended default and its status (`open` or `assumed`). A builder
  uses the default; the user can still overrule it.

## Template

```markdown
# <Product name> — Spec

<One paragraph: what it is, for whom, and the one job it does for them.>

Design: <claude.ai/design or figma URL>   ← only when one exists
Version: <first version name, e.g. MVP> · Updated: <YYYY-MM-DD>

## Users and roles

| Role | Who | Can |
|---|---|---|
| visitor | not signed in | browse the catalog, sign up |
| member | signed-in customer | order, see own orders |
| admin | staff | manage products, see all orders |

## Requirements

### <Feature name>

- R-01 must — <one observable outcome>
  - Given <state>, when <action>, then <result with values>
  - Given <edge state>, when <action>, then <error or limit result>
- R-02 should — <outcome>
  - Given …, when …, then …
- R-03 could — <outcome>

### <Next feature>

…

## Key journeys

1. **<Journey name>** — <role>: <step> → <step> → <step> (R-01, R-04, R-09)

The 3–5 paths a user would notice broken first; the builders turn them into end-to-end tests.

## Data

| Entity | Fields | Relations |
|---|---|---|
| User | id: uuid, email: string (unique, required), name: string, role: enum(member\|admin), createdAt: datetime | has many Order |
| Order | id: uuid, userId: id → User, status: enum(pending\|paid\|shipped), total: decimal(10,2) | belongs to User, has many OrderLine |

Rules that cross fields go below the table, one per line (an order total equals the sum of its
lines; an email is stored lowercased).

## Interfaces

| Interface | Kind | Serves | Inputs → outputs |
|---|---|---|---|
| Catalog | screen | R-01, R-02 | filters, page → product cards |
| Place order | endpoint | R-05 | cart → order with status pending |
| `export-orders` | command | R-12 | date range → CSV file |

## Non-functional requirements

- **Performance:** <figure>
- **Security and privacy:** <concrete rules — what is personal data, who sees what>
- **Accessibility:** <level, e.g. WCAG 2.2 AA> · **Languages:** <list> · **Devices:** <list>
- **Availability and data:** <backups, retention, deletion on request>
- **Constraints:** <only what the user imposed — a platform, language, host, budget or deadline>   ← omit when none

## Out of scope

- <what a builder must not add in this version>

## Open questions

| # | Question | Default | Status |
|---|---|---|---|
| Q-1 | Refunds in v1? | No — orders are cancelled before payment only | assumed |
```

Omit a section that does not apply (no `## Users and roles` for a single-user CLI), never leave
it as a heading with nothing under it.
