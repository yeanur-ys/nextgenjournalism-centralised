# Development

## Run the backend natively

`pnpm infra:up` runs everything except the frontend in Docker. To work on the Go API outside Docker, stop its container first, because both use port 8080:

```bash
docker compose -f infra/docker-compose.yml stop go-backend
cd apps/go-backend
cp .env.example .env
set -a; source .env; set +a
go run ./cmd/api
```

The app reads environment variables and doesn't load `.env` by itself, which is what the `set -a` line is for. Every value also has a local default.

## Run the Python worker natively

```bash
docker compose -f infra/docker-compose.yml stop python-worker
cd apps/python-worker
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python src/main.py
```

## Upgrade an existing database

New databases get the full schema automatically. For one created before these migrations existed, apply them in order:

```bash
for m in 0002_add_credential_verification 0003_auditor_reputation_and_locks; do
  docker compose -f infra/docker-compose.yml exec -T postgres \
    psql -U ngj -d nextgenjournalism < packages/database/postgres/migrations/$m.sql
done
```

## Checks

```bash
pnpm lint
pnpm check-types
pnpm build
(cd apps/go-backend && go vet ./... && go test ./...)
```

GitHub Actions runs the frontend and backend checks on every push and pull request that touches them.

## Configuration

| Variable | Default | Notes |
|---|---|---|
| `APP_ENV` | `development` | Set to `production` to turn on the safety checks below |
| `JWT_SECRET` | development value | In production, the API won't start unless this is changed and at least 32 characters long |
| `CORS_ALLOW_ORIGINS` | `http://localhost:3010` | Comma-separated. `*` is rejected in production |
| `DATABASE_URL`, `REDIS_URL`, `NEO4J_URI`, `NEO4J_USER`, `NEO4J_PASSWORD`, `KAFKA_BROKERS` | local Docker services | |
| `NEXT_PUBLIC_API_URL` | `http://localhost:8080` | Frontend only; see `apps/frontend/.env.example` |

The passwords in `infra/docker-compose.yml` and the `.env.example` files are for local development. Replace them all before deploying anywhere.
