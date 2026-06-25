# Sprinto

A glassmorphic Flutter task manager — feature-first Clean Architecture, Cubit
state management, and a bespoke glass design system.

> The full README (architecture overview, screenshots, run/setup instructions,
> dependency rationale, API/JWT notes) is written in the documentation phase.
> This file currently captures the caching behavior and known limitations.

## Caching

Reads use a **read-through Hive cache** layered behind the repositories
(`projects` and a project's `tasks`). On a read the repository fetches remote,
updates the cache, and returns; if the request fails with a connectivity error
it falls back to the last-known cached data (when present), otherwise it surfaces
the normal failure. The Cubits, domain, and UI are unaware of where the data
came from — they only ever see entities.

As a result, a cold **offline launch still shows your last-seen projects and
their tasks** instead of an error screen, with a subtle "Offline — showing saved
data" banner. Cached values are stored as raw JSON keyed by id (no Hive codegen).

## Future work

- **Offline writes.** This is deliberately *read* caching, **not full
  offline-first**: create/edit/delete and status changes still require
  connectivity (a rose snackbar is shown when attempted offline). A full
  implementation would add a write queue, optimistic local persistence, and
  background sync with conflict resolution.
- **Refresh-token hardening** (e.g. rotation reuse detection, secure-enclave
  storage).
