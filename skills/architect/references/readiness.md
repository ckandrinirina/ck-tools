# Readiness — the audit a spec and architecture must pass

A document is build-ready when a builder that cannot ask questions — `/ck-oneshot:shot`'s
doc-reader and blueprinter, `/ck-code-lite:start`, `/ck-code:plan` — finds nothing to guess.
These checks mirror what those readers report as `GAPS` and `CONTRADICTIONS`.

## 1. Gap list — what to look for while understanding

A gap is any of these that no source or answer settles:

- who the users are and what each role may do
- what the first version includes and excludes
- an entity a requirement stores or shows, without its fields
- an interface a requirement implies, without its inputs and outputs
- an integration named without its provider (payments, email, maps, auth)
- a stack, hosting or storage choice
- an adjective where a number belongs (fast, many, secure, scalable)
- what happens on the error path of a `must` (empty, limit, refused, offline)
- data lifecycle — retention, deletion, export

## 2. Checks

Each check is pass or fail, with the `file:line` of every failure. Weight in brackets.

### Spec (50)

1. **[8]** Every requirement has an ID, one priority (`must | should | could`) and one
   observable outcome.
2. **[10]** Every `must` and `should` has a `Given … when … then …` criterion with concrete
   values; every `must` names at least one edge or error case.
3. **[8]** Every entity a requirement stores or shows is in `## Data`, with typed fields.
4. **[8]** Every interface a requirement implies is in `## Interfaces`, tied to its IDs; every
   interface serves at least one requirement.
5. **[6]** 3–5 key journeys, each citing the requirement IDs it walks through (none for a
   library with no user path).
6. **[5]** Non-functional requirements are figures or concrete rules, never adjectives.
7. **[5]** `## Out of scope` exists; every Open question has a default and a status.

### Architecture (40)

8. **[8]** Every stack line names one choice with a version and a `verified` date from this run
   (or, in an existing codebase, the manifest's version); no "e.g.", no "or".
9. **[10]** Every endpoint, event or cross-component call has method/path or name, typed
   request, typed response, error codes and auth; one shared error shape.
10. **[8]** Every spec entity is in the data model with column types, keys and constraints, and
    the data model holds no entity the spec lacks.
11. **[6]** Components have one responsibility each and the `Calls` column has no cycle; the
    folder structure gives every component a place.
12. **[4]** Every choice the spec did not make is a decision with an alternative and a reason.
13. **[4]** Security names authentication, authorization per role, input validation and
    secrets; Commands lists install, build, test and lint.

### Across both (10)

14. **[6]** No contradiction — the same name, type, limit, role or count agrees in both
    documents and within each (a field `total: decimal` in the spec and `total int` in the
    model is one).
15. **[4]** Every `must` requirement is reachable — an interface serves it and a component owns
    that interface.

A check that does not apply (no UI → no screens; a CLI → no auth) passes. Score = sum of the
passed weights.

## 3. Report

```
## Readiness — <score>/100
PASS  <n> checks
FAIL  <check #> <short name> — <file:line> <what is missing>
      …
CONTRADICTIONS
      <file:line> vs <file:line> — <the two statements>
OPEN  <n> questions (<n> assumed)
```

Below 80 the documents are not handed off as ready — say what still fails. A builder can run
on them, but will guess the failed points.
