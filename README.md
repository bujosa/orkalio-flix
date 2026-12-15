<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/bujosa/onza/main/brand/onza-dark.svg">
  <img src="https://raw.githubusercontent.com/bujosa/onza/main/brand/onza.svg" alt="Onza" width="220">
</picture>

# OnzaFlix — Full-Stack Netflix-Style Streaming Platform in Onza

**OnzaFlix** is a complete, real-world full-stack streaming platform built 100% in modular **Onza (`.oz`)** — with zero npm dependencies on the backend, zero third-party UI libraries on the frontend, and SQLite persistence built in.

It showcases how to organize a medium-to-large Onza application using **folder barrel imports**, **declarative HTTP middleware**, **HMAC-SHA256 authentication**, **reactive dark-cinema UI**, **offline vector SVG poster art**, and an **interactive Canvas/Shader Cinema Player**.

---

## Features

- **Netflix-Style Dark Cinema Frontend (`/`)**
  - Sticky frosted-glass navbar (`Home`, `Movies`, `Series`, `My List`, live search, and `Studio` admin link).
  - Multi-profile switcher (**Alex**, **Maya**, **Kids**) with instant server-side **Kids Mode** maturity filtering (`G`, `PG`, `TV-G`, `TV-PG` only) and real HMAC-SHA256 bearer session cookies.
  - Full-width **Hero Billboard** with `99% Match`, Top-10 rank badge, `▶ Play Now`, `+ My List`, and `More Info`.
  - **Continue Watching** rail per profile backed by SQLite with live progress bars, `Resume`, and `Remove`.
  - **Trending Now** and **Genre Filter** rails (`All`, `Sci-Fi`, `Thriller`, `Action`, `Drama`, `Documentary`).
  - **Title Detail Modal** with synopsis, cast, and live **Community Reviews** (1–5 stars with model-level `where` constraints and `@rate_limit`).
  - **Interactive Cinema Player Modal** powered by Onza's `<Canvas>` + `<Shader>` (`aurora` / `plasma` / `ocean`) + `<Particles>` with Play/Pause, `-5m` / `+10m` / `Finish` controls that persist watch progress to SQLite.
  - **100% Offline Vector Poster Art** generated in pure Onza (`views/posters.oz`) via `crypto.base64_encode` — zero external image URLs that can break.
- **Creator & Catalog Studio (`/studio`)**
  - Live KPI dashboard (`StudioStats`: total titles, movies/series split, total streams, reviews, profiles, active region from middleware `http.ctx`).
  - Automatic director HMAC bearer authentication (`ProfileApi.sign_in` + `ui.set_token`).
  - Publish new Originals and delete catalog entries live.
- **Declarative Middleware & Uniform Errors (`middleware/index.oz`)**
  - `@before "/api/*"` — attaches request context (`region`, `profile_id`) and `X-Powered-By` / `X-OnzaFlix-Region` headers.
  - `@middleware fn require_studio_key()` + `@use(mw.require_studio_key)` — guards external Studio Partner REST endpoints (`POST/DELETE /api/studio/titles`).
  - `@after "/api/*"` — tags every API response with `X-OnzaFlix-Status`.
  - `@on_error` — formats all API errors (400, 401, 404, 429) into a typed `ErrorBody` JSON contract.

---

## Modular Project Structure

```text
onza-flix/
├── onza.json            # Manifest (entry: app.oz, target: all)
├── app.oz                 # Entry point stitching modules, routes & inline tests
├── styles/
│   └── cinema.css          # Dark obsidian & #E50914 cinema stylesheet
├── models/
│   └── index.oz           # Title, Profile, WatchEntry, Review, StudioStats, AuthSession, ErrorBody
├── middleware/
│   └── index.oz           # @before, @middleware, @after, @on_error
├── services/
│   ├── index.oz           # Re-export barrel
│   ├── catalog.oz         # CatalogApi & StudioAdminApi (@cache, @auth, @use)
│   ├── playback.oz        # PlaybackApi (My List, Watch Progress, @rate_limit Reviews)
│   └── profiles.oz        # ProfileApi (Profiles + HMAC-SHA256 token & cookie session)
└── views/
    ├── index.oz           # Re-export barrel
    ├── posters.oz         # Netflix theme & offline SVG poster generator
    ├── home.oz            # Main streaming UI, Modals & Canvas Cinema Player
    └── studio.oz          # /studio Creator & Catalog Admin dashboard
```

---

## Quickstart

Requires the [`onza`](https://github.com/bujosa/onza) compiler and Node.js 22+ (or Bun):

```sh
# 1. Type-check, run all inline tests, and build production bundles
onza verify --minify

# 2. Start live development server (hot reload + SQLite WAL)
onza dev
```

Open **`http://localhost:3000`** for the streaming UI, **`http://localhost:3000/studio`** for the Catalog Studio, and **`http://localhost:3000/_onza/docs`** for interactive OpenAPI 3.1 docs.

You can also target Cloudflare Workers / Deno Edge directly:

```sh
onza build --target edge --minify
```

---

## REST API Reference

Every `/api/*` response includes `X-OnzaFlix-Region`, `X-OnzaFlix-Status`, `X-Request-Id`, and `Server-Timing`.

| Method | Path | Protection | Description |
|---|---|---|---|
| `POST` | `/api/seed` | Public | Idempotently seeds 10 Originals, 3 profiles, watch history & reviews |
| `GET` | `/api/titles` | `@cache 15` | Browse/filter catalog (`?genre=Sci-Fi&kind=Movie&q=jupiter&kids=true`) |
| `GET` | `/api/titles/featured` | Public | Featured hero billboard title |
| `GET` | `/api/titles/trending` | Public | Top-10 ranked titles |
| `GET` | `/api/titles/:id` | Public | Fetch single title (404 formatted via `@on_error`) |
| `POST` | `/api/titles` | `uses [auth.user]` | Publish new title with bearer token |
| `DELETE` | `/api/titles/:id` | `uses [auth.user]` | Delete title with bearer token |
| `GET` | `/api/studio/stats` | Public | Live catalog & stream KPIs + active region |
| `POST` | `/api/studio/titles` | `@use(require_studio_key)` | Studio Partner publish (`x-studio-key: studio-demo-2026`) |
| `DELETE` | `/api/studio/titles/:id` | `@use(require_studio_key)` | Studio Partner remove (`x-studio-key: studio-demo-2026`) |
| `GET` | `/api/profiles` | Public | List viewer profiles |
| `POST` | `/api/profiles` | Public | Create a new profile (up to 8) |
| `POST` | `/api/auth/session` | Public | Issue HMAC-SHA256 bearer token + `onzaflix_profile` cookie |
| `GET` | `/api/profiles/:profile_id/watch` | Public | Fetch Continue Watching & My List entries for profile |
| `POST` | `/api/profiles/:profile_id/mylist/:title_id` | Public | Toggle title in profile's My List |
| `POST` | `/api/profiles/:profile_id/progress/:title_id` | Public | Save watch progress (`{"seconds": 1800}`) & auto-mark completion |
| `DELETE` | `/api/profiles/:profile_id/progress/:title_id` | Public | Clear Continue Watching progress |
| `GET` | `/api/titles/:title_id/reviews` | Public | List community reviews for a title |
| `POST` | `/api/titles/:title_id/reviews` | `@rate_limit 30` | Post 1–5 star review |

### Sample `curl` Calls

```sh
# Browse Sci-Fi titles with custom region header
curl -i -H "x-onzaflix-region: eu-west" "http://localhost:3000/api/titles?genre=Sci-Fi"

# Sign in as Alex to get a bearer token & session cookie
curl -i -X POST -H "Content-Type: application/json" \
  -d '{"profile_id":"p-alex"}' \
  http://localhost:3000/api/auth/session

# Publish via middleware-protected Studio Partner API
curl -i -X POST -H "Content-Type: application/json" \
  -H "x-studio-key: studio-demo-2026" \
  -d '{"name":"Eclipse Drift","tagline":"Night falls forever.","synopsis":"A deep-orbit rescue.","genre":"Sci-Fi","kind":"Movie","year":2026,"maturity":"PG-13","duration_min":114}' \
  http://localhost:3000/api/studio/titles
```

---

## Production Output Sizes (`--minify`)

| Artifact | Size | Notes |
|---|---:|---|
| `dist/web/index.html` | ~2.4 KB | SEO-ready shell |
| `dist/web/styles.css` | ~26 KB | Tree-shaken base CSS + `cinema.css` |
| `dist/web/app.js` | ~120 KB | Reactive VDOM + Canvas Shader/Particles Player + SVG Posters + RPC |
| `dist/server/server.mjs` | ~206 KB | Zero-dependency Node/Bun server + SQLite WAL + OpenAPI 3.1 |
| `dist/edge/worker.mjs` | ~119 KB | Web-Standard Fetch worker (zero `node:*` imports) |
| `dist/mobile/App.tsx` | Included | Ready-to-run React Native / Expo screen |

---

## License

MIT
