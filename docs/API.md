# API reference

The Go API listens on `http://localhost:8080`. Protected routes need an `Authorization: Bearer <token>` header; log in or sign up to get a token, which is valid for 24 hours. A missing or invalid token returns `401`, and the wrong role returns `403`.

FR and NFR codes refer to the project's Software Requirements Specification.

| Method | Path | Role | Notes |
|---|---|---|---|
| GET | `/health` | public | liveness check |
| POST | `/auth/login` | public | returns `{ token, role, userId }` |
| POST | `/auth/signup` | public | journalist or auditor only — see NFR-6 note above |
| GET | `/articles` | public | newest first; `?page=` and `?pageSize=` (default 100) |
| GET | `/articles/{id}` | public | single article + its tagged claims and their verdicts — the reader page |
| GET | `/articles/mine` | journalist | your own articles |
| POST | `/articles` | journalist | create (FR-3/FR-4) |
| POST | `/articles/{id}/read` | public | increments readership (Postgres + Redis) |
| POST | `/articles/{id}/claims` | journalist | tag a `#Claim` (FR-3) |
| POST | `/claims/{id}/self-correct` | journalist | mark your own pending claim self-corrected |
| POST | `/appeals` | journalist | stake rank score to dispute (FR-5) |
| GET | `/claims/mine` | journalist | claims across your own articles |
| GET | `/auditor/me` | auditor | your reputation, trust weight, available stake and vote record |
| GET | `/claims/pending` | auditor | claims awaiting consensus (FR-7); `?page=` and `?pageSize=` (default 20) |
| POST | `/claims/{id}/votes` | auditor | requires `credential_verified`; stake + vote (FR-6); auto-resolves + slashes (FR-7/FR-8) |
| POST | `/admin/articles/{id}/retract` | admin | tombstone + rank penalty (FR-13/14/15) |
| GET | `/admin/auditors/pending` | admin | auditors awaiting credential review (NFR-6) |
| POST | `/admin/auditors/{id}/verify` | admin | approve an auditor's linked credential |
| GET | `/journalists/{id}/graph` | public | nodes/edges for one journalist's Sigma.js graph, read from Neo4j |
| GET | `/graph` | public | the platform-wide epistemic graph: every article, lineage + co-tag edges, Louvain clusters named by dominant tag (`?limit=` up to 10000) |
| GET | `/leaderboard` | public | top 50 by rank score (Redis sorted set) |

## Examples

Sign up as a journalist:

```bash
curl -X POST http://localhost:8080/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"journalist@example.com","password":"password123","displayName":"Demo Journalist","role":"journalist"}'
```

Sign up as an auditor. Auditors need a credential URL and at least one category tag, and can't vote until an admin approves them. They start with a reputation of 10 so they have something to stake.

```bash
curl -X POST http://localhost:8080/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"auditor@example.com","password":"password123","displayName":"Demo Auditor","role":"auditor","credentialUrl":"https://orcid.org/0000-0000-0000-0000","tags":["Economic Analyst"]}'
```

Publish an article:

```bash
curl -X POST http://localhost:8080/articles \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"title":"First story","body":"...","signature":"dev-sig"}'
```
