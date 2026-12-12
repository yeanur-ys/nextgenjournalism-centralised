# Architecture

## Data flow

Postgres is the source of truth. Neo4j holds a read-optimised copy of the article graph, and Redis caches the leaderboard.

1. The Go API writes articles, claims and votes to **Postgres**.
2. **Debezium** reads the Postgres write-ahead log and publishes each change to **Kafka**.
3. A consumer in the Go backend mirrors those changes into **Neo4j**: articles become nodes, parent links become `SEQUENCE_OF` edges, and claim categories become `HAS_TAG` edges. It retries with backoff if Kafka isn't reachable.
4. The **Python worker** polls Neo4j every 30 seconds, runs Louvain community detection and writes a `clusterId` back to each article.
5. The frontend reads the graph through the API and renders it with Sigma.js (WebGL).

## Scoring

| Formula | Definition |
|---|---|
| Journalist rank score | `R = log10(1 + V) + 1.0·Cvd + 1.5·Csc − 4.0·Cf` |
| Corruption factor | `Cf / (Cvd + Csc + Cf)` |
| Auditor trust weight | `Wa = log10(1 + Vs) · (1 − Vf / Vtotal)` |

`V` is readership. `Cvd`, `Csc` and `Cf` count verified, self-corrected and false claims. `Vs` and `Vf` count an auditor's votes that agreed and disagreed with the final verdict.

## How a claim is resolved

A verdict is reached only when both conditions hold on the same side:

1. At least two auditors on that side have **non-overlapping category tags**.
2. That side carries **more weight**, where a vote's weight is `stake × (1 + trust weight)`. A tie stays open.

The claim status, article counters, journalist score and auditor stakes are then settled in one database transaction. Auditors who agreed with the verdict get their stake back plus 50%; those who disagreed lose it.

## Frontend MVC (`apps/frontend/src/`)

| Layer | Path | Role |
|---|---|---|
| View | `app/**/page.tsx`, `layout.tsx` | Route components — render only, no fetching or business logic |
| Controller | `hooks/use*.ts` | Data fetching, local state, and view-specific business rules (e.g. `useJournalistDashboard` decides which margin notes to show) |
| Model | `lib/models/*.ts` | One file per backend domain (`articles.ts`, `claims.ts`, `votes.ts`, …) — thin wrappers over `lib/api.ts` calling go-backend endpoints |
| Shared | `types/domain.ts` | Types shared by every layer |
| — | `components/` | Reusable presentational pieces (`DashboardNav`, `HighlightableText`, `ui/Button`, …) shared across views |
| — | `graph/` | Sigma.js/WebGL-specific rendering: shaders, semantic zoom, cluster labels — used by `components/LineageGraph.tsx` and `app/graph/page.tsx` |
| — | `lib/auth.ts`, `lib/crypto.ts` | Session storage/role helpers and client-side article signing, independent of any one domain |

A page never calls `lib/models` directly — it calls a hook, which calls a
model function. Keeping business rules (what counts as noteworthy, what an
auditor's available stake is) in hooks rather than in `lib/models` or the page
component is deliberate: models stay dumb HTTP wrappers, views stay dumb
render functions.

## Backend MVC (`apps/go-backend/internal/`)

| Layer | Path | Role |
|---|---|---|
| Model | `models/` | Domain types + all DB/business logic (`article.go`, `claim.go`, `vote.go`, `user.go`, `ranking.go` for the trust-weight formula) — the only layer that talks to Postgres/Neo4j directly |
| Controller | `controllers/` | HTTP handlers — decode request, call a model function, hand the result to a view |
| View | `views/` | Response-shape structs (e.g. `SessionView`) — keeps JSON wire format decisions out of both controllers and models |
| — | `server/` | Route table (`routes.go`), middleware, CORS |
| — | `auth/` | JWT issuing/verification, request-context helpers |
| — | `db/`, `redisstore/`, `kafka/` | Connection setup for Postgres/Neo4j, Redis, and the Kafka producer/consumer used by CDC-sync |
| — | `config/` | Env var loading |

`cmd/api/main.go` wires all of the above together and starts the HTTP server.
