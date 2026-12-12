# Demo data

Every demo account uses the password `password123`. These are for local development only.

## Small dataset

Two files populate enough realistic data to actually see the graph features
(cluster legend, era legend, corruption-factor coloring, the pulsing
under-dispute state) without publishing everything by hand first.

- `packages/database/postgres/seed.sql` — users, articles, claims, one vote,
  one active appeal.
- `packages/database/neo4j/seed.cypher` — the same articles mirrored directly
  into the graph (with `clusterId`/`createdAt` precomputed), so the graph
  renders immediately without needing Kafka + Debezium + the Python worker
  running first. In a real deployment this data flows in automatically via
  the CDC pipeline the moment an article is created in Postgres — this file
  exists purely so you can see the graph without also standing up the whole
  pipeline just to try it.

### Load it

```bash
pnpm db:seed
docker compose -f infra/docker-compose.yml exec -T neo4j cypher-shell -u neo4j -p ngj_dev_password < packages/database/neo4j/seed.cypher
```

If the Debezium connector is registered, skip the second command: the pipeline fills Neo4j for you.

Both are safe to re-run — articles/claims are upserted by fixed ID and the
Postgres side skips rows that already exist.

### What you'll see

Sign in as `journalist1@example.com` / `password123` (Amara Osei) and open
her public profile graph:

- **Two clusters**: a 4-story "budget" chain and a 2-story "transit" chain,
  toggleable in the cluster legend.
- **A pulsing amber node** — "Officials Deny Pension Mismanagement" has an
  active appeal filed against it.
- **Color variation**: that same node and its neighbors show the Corruption
  Factor gradient from neutral toward red; the rest stay clean.
- **Size variation**: readership spans 800 to 10,000 across the two chains.
- **Era spread**: the budget chain's oldest story is 140 days back ("Older"),
  its most recent 2 days back ("Last 30 days") — the era legend should show
  more than one bucket.

Sign in as `journalist2@example.com` / `password123` (Devon Cole) to see a
third cluster (a layoffs story with heavier false-claim concentration and a
self-correction), plus one retracted article rendered greyed-out.

Sign in as `auditor1@example.com` (verified, tag: Economic Analyst) or
`auditor2@example.com` (verified, tag: Geopolitical Analyst) to see resolved
claims on their dashboard's history, or `auditor3@example.com` (**not yet
verified** — sign in as `admin@example.com` to approve her credentials first,
under **Auditors** in the admin nav) to see the credential-verification gate
firsthand: she can sign in immediately but can't vote until approved.

Two claims are seeded `pending` with no votes yet — sign in as a verified
auditor and check `/auditor/dashboard` to actually cast votes and watch
cross-tag consensus resolve one live.

## Large dataset

Community detection, semantic zoom and the leaderboard need hundreds of articles to be interesting. Register the Debezium connector first, so that the rows stream into Neo4j:

```bash
pnpm debezium:register
pnpm db:seed:large
```

It creates 14 journalists, 16 auditors (3 awaiting approval), 900 articles in lineage chains across 12 categories, about 2,250 claims and 1,500 votes, plus active appeals and retractions. The accounts are `journalist1@demo.nextgenjournalism.test`, `auditor1@demo.nextgenjournalism.test`, … and `admin@demo.nextgenjournalism.test`.

The data is deterministic and safe to reload: only rows belonging to those demo accounts are replaced.
