# docs/architecture.md — template and rules

How the spec is built: the stack, the parts and their boundaries, the data model, the exact
contracts between parts, and every decision with its reason. A builder reads it to fix every
shared name before code is written, so nothing here may be vague.

## Rules

- **Stack lines** — `- **<Role>:** <Name> <major.minor> — verified <YYYY-MM-DD>`, one choice
  each, the version from a registry lookup in this run. Up to 4 idiom bullets under a line, only
  where the current major changed how code is written. Never "e.g.", never two options.
- **Components** — each part with its single responsibility, what it owns (data, routes,
  screens), and what it may call. A part never reaches into another's storage.
- **Data model** — the spec's entities as stored: table or collection, column types, keys,
  indexes, constraints, cascade rules. Every spec entity appears; no stored entity is missing
  from the spec.
- **Contracts** — every endpoint, event, message or public function another part calls: method
  and path, request fields with types, response fields with types, error codes, auth required.
  One error shape for the whole system. These are what parallel builders code against.
- **Folder structure** — top folders with one line of purpose each; enough that two builders
  never create the same file.
- **Decisions** — `<choice> over <alternative> — <reason>`, one line. Every choice the spec
  did not make (database, auth method, state handling, hosting) is a decision here.
- **Testing** — where logic can break (rules, validation, permissions, state transitions) gets
  unit tests; the spec's key journeys get end-to-end tests. Name the tools, never a coverage
  target.
- **Commands** — install, dev, build, test, lint as they will be typed, once the stack is
  chosen.
- Contracts and types only — never an implementation.

## Template

```markdown
# <Product name> — Architecture

<One paragraph: the shape of the system (a single server serving a SPA and a JSON API over one
database, say) and why that shape fits the spec.>

Spec: docs/spec.md · Updated: <YYYY-MM-DD>

## Stack

- **Runtime:** Node 24 LTS — verified 2026-12-08
- **Language:** TypeScript 5.9 — verified 2026-12-08
- **Framework:** <name version> — verified <date>
  - <idiom that changes the code written>
- **Storage:** <name version> — verified <date>
- **Auth:** <method and library> — verified <date>
- **Testing:** <unit tool> · <e2e tool> — verified <date>
- **Package manager:** <name version>
- **Hosting:** <target> (<why, one clause>)

(Format only — every version is looked up.)

## Components

| Component | Responsibility | Owns | Calls |
|---|---|---|---|
| web | screens and client state | routes `/`, `/cart`, `/orders` | api |
| api | HTTP handlers, validation, auth | `/api/*` | domain, db |
| domain | business rules, no I/O | pricing, order states | — |
| db | schema, queries, migrations | all tables | — |

<A diagram in a ```mermaid block when there are more than four components or any async flow.>

## Data model

| Table | Columns | Keys and constraints |
|---|---|---|
| users | id uuid, email text, name text, role text, created_at timestamptz | pk id · unique lower(email) · role in (member, admin) |
| orders | id uuid, user_id uuid, status text, total numeric(10,2) | pk id · fk user_id → users on delete restrict · index (user_id, created_at) |

Migrations: <tool and where they live>. Seed data: <what the first run needs>.

## Contracts

Error shape for every endpoint: `{ "error": { "code": "<UPPER_SNAKE>", "message": "<text>" } }`.

| Method and path | Auth | Request | Response | Errors |
|---|---|---|---|---|
| POST /api/orders | member | `{ lines: { productId: uuid, qty: int ≥ 1 }[] }` | 201 `{ id: uuid, status: "pending", total: string }` | 400 EMPTY_CART · 409 OUT_OF_STOCK |
| GET /api/orders | member | query `page: int = 1` | 200 `{ items: Order[], next: int \| null }` | — |

Events or messages, when any: `<name>` — producer → consumer, payload fields with types.

## Key flows

1. **<Flow>** — <component> → <component>: <what passes> → <result> (R-05)

The flows with more than one component, a state change or a failure path worth naming.

## Folder structure

```
src/
  web/        screens and components, one folder per route
  api/        route handlers, one file per resource
  domain/     pure business rules, a .test.ts beside each
  db/         schema, queries, migrations
e2e/          one spec per key journey
```

## Security

- **Authentication:** <how a session or token is issued, stored, expired>
- **Authorization:** <the rule per role, enforced in which component>
- **Input:** <validated where, with what>
- **Secrets:** <env vars by name, never committed> · **Personal data:** <what, where, retention>

## Testing

- Unit: <tool> — <the logic that gets tests>
- End-to-end: <tool> — the spec's key journeys, one spec each

## Commands

- install: <command>
- dev: <command>
- build: <command>
- test: <command>
- lint: <command>

## Deployment

<Target, build artifact, env vars by name, how a migration runs on deploy.>

## Decisions

- <choice> over <alternative> — <reason>

## Risks

- <risk> — <mitigation or the trigger to revisit>
```

An existing codebase: the Stack is read from its manifest and lockfile (no lookup, no
`verified` date needed), Components and Folder structure describe what is there, and the parts
the change adds are marked `(new)`.
