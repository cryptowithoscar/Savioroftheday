# Savioroftheday

A free, community-powered connectivity discovery and configuration platform with a Telegram Mini App, public service directory, network intelligence, and contribution-based community rewards.

## Current status

The initial foundation includes a React + TypeScript + Vite dashboard shell, a Go HTTP API, PostgreSQL schema foundation, Docker Compose development setup, basic backend tests, and GitHub Actions CI.

Live statistics, protocol compatibility, Telegram authentication, configuration generation, and NFT rewards are **not implemented yet**. The UI labels telemetry as unavailable rather than showing fabricated numbers.

## Quick start

Requirements: Docker Engine and Docker Compose.

1. Copy `.env.example` to `.env`.
2. Start the stack:

   ```bash
   docker compose up --build
   ```

3. Open the Mini App shell at http://localhost:5173.
4. Check API liveness at http://localhost:8080/health/live.
5. Check API overview at http://localhost:8080/api/v1/statistics/overview.

Stop with `docker compose down`. PostgreSQL data persists in a Compose volume.

## Local development

Backend:

```bash
cd backend
go test ./...
go run ./cmd/api
```

Frontend:

```bash
cd apps/miniapp
npm install
npm run dev
```

## Configuration and security

See `.env.example`. The default PostgreSQL password is only for local development. Replace it before exposing any service. Do not commit `.env` files or credentials.

This is an early development foundation, not production-ready. Telegram auth, operator authorization, rate limiting, secret encryption, SSRF-safe monitoring, and hardened deployment must be implemented and reviewed before public launch.

See [Foundation architecture](docs/architecture/FOUNDATION.md).
