# VerdictAI

VerdictAI is a learning project for multi-agent insurance claim evaluation using relational, vector, and graph data.

## Project specifications

- [Mission](specs/mission.md)
- [Constitution](specs/constitution.md)
- [Technology stack](specs/tech-stack.md)
- [Enterprise architecture and data flow](specs/architecture.md)
- [Roadmap](specs/roadmap.md)
- [Original synthetic auto-claim intake template](specs/auto-claim-intake-template.md)
- [Synthetic auto-claim starter dataset](data/synthetic_claims/README.md)

Write and review a feature specification before implementing it.

## Prerequisites

- Git
- Python 3.11 or newer
- Node.js 20 or newer
- Docker Desktop with Docker Compose

## Get the project

Clone the private repository (GitHub authentication is required):

```powershell
git clone https://github.com/rishishekhar/VerdictAI.git
cd VerdictAI
```

## Configure local services

Create a `.env` file in the project root with local-only values:

```env
POSTGRES_USER=verdictai
POSTGRES_PASSWORD=local-dev-only
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=verdictai
```

This file is ignored by Git. Do not reuse the example password elsewhere.

Validate the Compose configuration and start PostgreSQL and Redis:

```powershell
docker compose config --services
docker compose up -d
docker compose ps
```

The services should be `Up`. Check that they accept requests:

```powershell
docker compose exec postgres pg_isready -U verdictai -d verdictai
docker compose exec redis redis-cli ping
```

Expected results: `accepting connections` and `PONG`.

## Set up and run the backend

From the project root, in a backend terminal:

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
cd ..
python -m pip install -e ".[dev]"
cd backend
python -m uvicorn main:app --reload
```

Leave this terminal running. In another terminal, validate the API:

```powershell
Invoke-RestMethod http://127.0.0.1:8000/health
Invoke-RestMethod http://127.0.0.1:8000/ready
```

The responses should report `ok` and `ready`. Interactive API documentation is at <http://localhost:8000/docs>.

## Set up and run the frontend

In another terminal, from the project root:

```powershell
cd frontend
npm install
npm run dev
```

Open <http://localhost:3000>. The default Next.js page should load.

## Optional frontend checks

Stop the frontend dev server with `Ctrl+C`, then run these from the `frontend` directory:

```powershell
npm run lint
npm run build
```

## Current local setup

Docker Compose runs PostgreSQL and Redis. FastAPI and Next.js run in separate development terminals; the backend connects to local PostgreSQL using the `.env` username and password.

## AKS PostgreSQL authentication

The AKS backend uses its federated workload identity to obtain a Microsoft Entra token for each new PostgreSQL connection. It does not use `POSTGRES_PASSWORD`; local development continues to use the `.env` password. The backend identity has runtime-only database permissions, so run Alembic migrations separately as a database administrator.
