# nextGENjournalism

A news platform where every story keeps its history and every claim gets a public verdict. Journalists publish signed articles and tag the factual claims in them, independent auditors stake their reputation to verify those claims, and readers see the results without needing an account.

[![Frontend CI](https://github.com/yeanur-ys/nextgenjournalism-centralised/actions/workflows/frontend-ci.yml/badge.svg)](https://github.com/yeanur-ys/nextgenjournalism-centralised/actions/workflows/frontend-ci.yml)
[![Backend CI](https://github.com/yeanur-ys/nextgenjournalism-centralised/actions/workflows/backend-ci.yml/badge.svg)](https://github.com/yeanur-ys/nextgenjournalism-centralised/actions/workflows/backend-ci.yml)

![The epistemic graph: about 900 stories, coloured by topic community](docs/screenshots/graph.png)

| Auditor desk | Journalist desk |
|---|---|
| ![Auditor dashboard with reputation and claims to review](docs/screenshots/auditor.png) | ![Journalist dashboard with articles and claim results](docs/screenshots/journalist.png) |
| **Public leaderboard** | **Admin credential review** |
| ![Journalists ranked by score](docs/screenshots/leaderboard.png) | ![Admin approving auditor credentials](docs/screenshots/admin.png) |

*Screenshots show generated demo data.*

## What it does

- **Readers** browse stories, see the verdict on every claim, highlight passages and explore the graph. No account needed.
- **Journalists** publish signed articles, link follow-ups to earlier stories, tag claims, correct their own mistakes and appeal rulings.
- **Auditors** stake reputation to vote on claims. A claim is settled only when auditors from *different* specialities agree, and being wrong costs them their stake.
- **Admins** approve auditor credentials and handle legal retractions. A retracted story's text is removed but its place in the record remains.

## How it works

```mermaid
flowchart LR
  UI[Next.js frontend] --> API[Go API]
  API --> PG[(Postgres)]
  API --> RD[(Redis)]
  PG -- Debezium --> K[Kafka]
  K -- graph sync --> N4[(Neo4j)]
  W[Python worker] -- Louvain clusters --> N4
  N4 --> API
```

Postgres is the source of truth. Change data capture streams every write through Kafka into Neo4j, where a Python worker groups related stories with Louvain community detection. The frontend draws the result in WebGL. See [Architecture](docs/ARCHITECTURE.md) for the scoring formulas, consensus rules and code structure.

## Tech stack

| Part | Built with |
|---|---|
| Frontend | Next.js 16, React 19, TypeScript, Sigma.js (WebGL) |
| API | Go, pgx, JWT, bcrypt |
| Graph worker | Python, NetworkX, python-louvain |
| Data | PostgreSQL 16, Neo4j 5, Redis 7, Kafka with Debezium |
| Tooling | pnpm workspaces, Turborepo, Docker Compose, GitHub Actions |

## Run it locally

You need Docker, Node.js 20.9+ and pnpm 9. Docker needs about 4 GB of free memory.

```bash
git clone https://github.com/yeanur-ys/nextgenjournalism-centralised.git
cd nextgenjournalism-centralised
pnpm install

pnpm infra:up            # databases, Kafka, Go API and Python worker
pnpm debezium:register   # run once the containers are up, after about a minute
pnpm db:seed             # a few stories and one account per role
pnpm db:seed:large       # optional: 900 stories for the graph

pnpm --filter frontend dev
```

Open <http://localhost:3010>. The graph fills in over the first minute or so.

| Role | Email | Password |
|---|---|---|
| Journalist | `journalist1@example.com` | `password123` |
| Auditor | `auditor1@example.com` | `password123` |
| Admin | `admin@example.com` | `password123` |

These accounts and the passwords in the Docker setup are for local development only.

## Project structure

```text
apps/
  frontend/        Next.js app
  go-backend/      Go API and the Kafka-to-Neo4j sync
  python-worker/   Louvain clustering
packages/
  database/        Postgres schema, migrations, seeds and Neo4j queries
  config-*/        Shared ESLint and TypeScript settings
infra/             Docker Compose and service configuration
docs/              Documentation and screenshots
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md): data flow, scoring, consensus and code structure
- [API reference](docs/API.md): every endpoint, with examples
- [Development](docs/DEVELOPMENT.md): running services natively, checks and configuration
- [Demo data](docs/SEED_DATA.md): what the demo datasets contain

## Known limitations

- Article signing is a prototype: keys are generated in the browser for each session, and the server stores signatures without verifying them.
- The frontend isn't containerised yet, so it runs with `pnpm dev`.

## Team

Built for CSE470 (Software Engineering) at BRAC University by Ashfaq Khan Rafin, Maisha Jahan Fatima, MD. Yeanur Islam and Tahmidul Islam.
