# Sprinto

A production-quality Flutter task manager: sign in, browse your projects, drill
into a project, and manage its tasks — with a bespoke glassmorphic design system,
light/dark theming, optimistic updates, and offline-tolerant reads.

Sprinto talks to a separate FastAPI backend (JWT auth with refresh-token
rotation). It is built feature-first with Clean Architecture and `flutter_bloc`
(Cubit), and is kept at zero analyzer issues under a strict lint set.

---

## Features (mapped to the assessment)

| Area | What's there |
| --- | --- |
| **Authentication** | Register / login, JWT access + refresh stored in secure storage, **single-flight token refresh** on 401 with request replay, optimistic auto-login (cached user shown instantly, revalidated in the background), best-effort server logout. |
| **Projects** | List with a gradient progress ring (live `task_count`/`done_count`), pull-to-refresh, full **CRUD** (create/edit via a glass sheet, delete via confirm dialog), shimmer/error/empty/success frames. |
| **Tasks** | Per-project list with filter chips, **optimistic mark-done & status changes with rollback**, non-optimistic add, edit (title/priority), delete, and a subordinate priority marker beside the status pill. |
| **Profile & theming** | Identity from the auth session, **Light/Dark/System** toggle persisted across launches, sign-out. |

Cross-cutting: a reusable async-state switchboard (loading/error/empty/success),
a read-through Hive cache with an offline banner, and a glass design system
(cards, sheets, buttons, pills, FAB, nav) driven by design tokens.

---

## Architecture

Feature-first Clean Architecture. The dependency rule points inward only:

```
presentation  ─▶  domain  ◀─  data
```

- **domain** is pure Dart — entities, abstract repository contracts, and use
  cases. No Flutter, Dio, or Hive imports.
- **data** implements the contracts: `XModel extends XEntity` and owns
  `fromJson`/`toJson`, so a JSON key never reaches a Cubit. Datasources throw
  typed exceptions; repositories translate them to `Failure`s.
- **presentation** depends only on domain. It never imports anything from
  `data/` (grep `presentation/` for `data/` imports → zero).

```
lib/
  core/        config · constants · error · network · storage · theme · router · di · usecase · widgets · utils
  features/
    auth/      data · domain · presentation
    projects/  data · domain · presentation
    tasks/     data · domain · presentation
    profile/   presentation        # deliberately thin — no data/domain layer
```

### Why the architecture paid off

Phase 7 added a **read-through Hive cache** by changing **only the data layer**:
two local datasources plus a few lines in each repository (try remote → cache →
return; on a connectivity error serve cached data). The Cubits, the domain, and
every screen were **not touched** — they still receive plain entities and have no
idea whether the data came from the network or disk. That's the dependency rule
doing its job.

The same shows up in testing: because dependencies are injected via `get_it`,
mocking is trivial — the cubits take their use cases through the same
constructors used in production, so tests register mocks and nothing else
changes.

---

## Tech stack

| Package | Why |
| --- | --- |
| `flutter_bloc` (Cubit) | Method-based, predictable state with no event boilerplate; one freezed status-state per feature. |
| `freezed` + `json_serializable` | Immutable union/status states and model (de)serialization via codegen. |
| `get_it` | Service-locator DI (lazy singletons for services, factories for route-scoped cubits) → trivial test injection. |
| `dio` + `pretty_dio_logger` | HTTP client with request/error interceptors; debug-gated logging. |
| Single-flight refresh interceptor | A `QueuedInterceptorsWrapper` + dedup guard collapses concurrent 401s into exactly one `/auth/refresh` and replays the original requests. |
| `flutter_secure_storage` | Both JWTs in the Keystore/Keychain (the refresh token must never sit in plaintext). |
| `shared_preferences` | Non-sensitive theme-mode persistence (no keychain tax). |
| `go_router` | Declarative routing with one reactive `redirect` driven by `AuthCubit` (login, logout, and session-expiry all re-evaluate in one place). |
| `hive_ce` / `hive_ce_flutter` | Read-through cache (raw JSON keyed by id, no Hive codegen). |
| `fpdart` | `Either<Failure, T>` makes error handling explicit at every call site. |
| `equatable` | Value equality for pure-Dart entities. |
| `ThemeExtension`s | Glass + status tokens that have no `ColorScheme` slot, with `lerp` so light↔dark animates; widgets never hardcode a hex. |

The font (Plus Jakarta Sans) is **bundled** in `assets/fonts/` rather than
fetched at runtime (`google_fonts`), for offline robustness and no first-frame
fallback flash.

---

## Running the app

Requires **Flutter 3.38+ / Dart 3.10+** (sound null safety).

```bash
flutter pub get
dart run build_runner build          # freezed + json_serializable codegen
flutter run --dart-define=API_BASE_URL=https://dalyy-sprinto-backend.hf.space
```

The API base URL is injected at build time with `--dart-define=API_BASE_URL`;
it **defaults** to the live backend above, so the plain `flutter run` also works.
The bundled font is declared in `pubspec.yaml` and needs no extra setup.

---

## Backend

Sprinto is a client for a separate **FastAPI** service (deployed at
`https://dalyy-sprinto-backend.hf.space`). The wire format is snake_case; errors
follow the FastAPI shapes (`{"detail": "..."}` and the 422 validation list),
which the data layer parses into a single human-readable string.

| Method | Endpoint | Notes |
| --- | --- | --- |
| POST | `/auth/register` · `/auth/login` | → `{access_token, refresh_token, user}` |
| POST | `/auth/refresh` | rotates and invalidates the old refresh token |
| POST | `/auth/logout` | invalidates the refresh token (best-effort) |
| GET | `/auth/me` | current user |
| GET/POST | `/projects` | list / create |
| PATCH/DELETE | `/projects/{id}` | edit / delete (tasks cascade) |
| GET/POST | `/projects/{id}/tasks` | list / create |
| PATCH/DELETE | `/tasks/{id}` | partial update (status/title/priority) / delete |

**JWT handling.** Short-lived access token + long-lived refresh token, both in
secure storage. On a 401 the refresh interceptor performs a single-flight
rotation on an interceptor-free Dio (so it can't recurse) and replays the failed
request with the new bearer; if refresh fails it clears tokens and emits a
`SessionExpired` signal that the global `AuthCubit` turns into a logout.

**Build-hook pin (deliberate).** `flutter_secure_storage` is pinned to **v9**
and `path_provider_android` / `path_provider_foundation` are pinned via
`dependency_overrides`. The v10+ line and the newest path_provider platform
packages adopt native **build hooks** (`objective_c`/`jni`); `dart compile` —
and therefore `build_runner` codegen — rejects any package graph containing
build hooks on the current SDK. The pinned versions are hook-free; on v9 we
opt into `AndroidOptions(encryptedSharedPreferences: true)` for encrypted
at-rest storage. This keeps codegen working with no loss of functionality.

---

## Caching

Reads use a **read-through Hive cache** behind the repositories (projects, and a
project's tasks). A read fetches remote → updates the cache → returns; on a
connectivity error it falls back to the last-known cached data if present, else
surfaces the normal `NetworkFailure`. So a cold **offline launch still shows your
last-seen data** (with a subtle "Offline — showing saved data" banner) instead
of an error screen. Values are raw JSON keyed by id (no Hive codegen).

This is deliberately **read** caching, **not full offline-first** — writes still
require connectivity (a rose snackbar is shown when attempted offline).

---

## Testing

High-signal, behavior-focused (not coverage-chasing). Run:

```bash
flutter test
```

- **Token-refresh interceptor** (the crown jewel): single 401 → one refresh +
  replay; **concurrent 401s → exactly one `/auth/refresh`**; refresh failure →
  tokens cleared + `SessionExpired` once + rejected; a retried 401 doesn't loop;
  full original request (method/body/query) is replayed; non-401s pass through.
- **Cubits** (`bloc_test` + `mocktail`): projects load (data/empty), create
  success/failure, delete; tasks optimistic mark-done/status-change and delete
  with **rollback + transient error** on failure, add append; auth login
  success/failure and both auto-login paths.
- **Repository**: the cache **read-through fallback** (cached data on a
  `NetworkException`, `NetworkFailure` on an empty cache) — tested at the data
  layer, where that logic lives.
- **Widgets**: `AsyncStateView` renders the right frame per status; `StatusPill`
  takes its color from the theme extension.

---

## Screenshots

Captured on a device, in both themes.

| | Light | Dark |
| --- | --- | --- |
| Sign in | ![](docs/screenshots/sign_in_light.jpg) | ![](docs/screenshots/sign_in_dark.jpg) |
| Sign up | ![](docs/screenshots/sign_up_light.jpg) | ![](docs/screenshots/sign_up_dark.jpg) |
| Projects (Home) | ![](docs/screenshots/home_light.jpg) | ![](docs/screenshots/home_dark.jpeg) |
| Project details | ![](docs/screenshots/project_tasks_light.jpg) | ![](docs/screenshots/project_tasks_dark.jpg) |
| New project | ![](docs/screenshots/new_project_light.jpg) | ![](docs/screenshots/new_project_dark.jpg) |
| Profile | ![](docs/screenshots/profile_light.jpg) | ![](docs/screenshots/profile_dark.jpg) |

---

## Future work

- **Offline writes / sync.** Today writes are online-only. A full offline-first
  build would add a write queue, optimistic local persistence, and background
  sync with conflict resolution.
- **Refresh-token hardening.** Rotation-reuse detection and secure-enclave
  storage.
- **Card → details Hero.** The transition currently degrades to a plain fade
  because details is on the root navigator, outside the shell's Hero scope;
  moving it under the shell navigator (or a custom shared-axis transition) would
  restore the flight.
