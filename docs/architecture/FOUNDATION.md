# Foundation architecture

## Implemented foundation

- React, TypeScript, Vite Mini App dashboard shell.
- Go standard-library HTTP API with liveness/readiness placeholders.
- PostgreSQL schema foundation for users, operators, servers, services, health checks, aggregate usage, configuration issuance metadata, reports, and simulation-credit ledger.
- Docker Compose development environment and basic CI workflow.

The API explicitly reports telemetry as unavailable until real collection exists. Empty client/protocol endpoints are scaffolding, not claims of compatibility.

## Architecture direction

Use a modular monolith: auth, users, operators, servers, services, protocols, client adapters, configurations, statistics, recommendations, monitoring, moderation, rewards, and arena. Keep public API DTOs separate from database models.

## Trust and privacy

- Verify Telegram Mini App init data server-side before trusting identity.
- Never accept a Telegram user ID supplied by an unverified client field.
- Public directory responses must never include credentials, private keys, internal management endpoints, or user tokens.
- Encrypt secrets at the application layer with keys kept outside PostgreSQL.
- Never log generated connection strings or credential payloads.
- Collect privacy-preserving aggregate telemetry only; never collect browsing destinations or DNS query contents.
- Never represent illustrative or missing metrics as live measurements.
- Monitoring must defend against SSRF, DNS rebinding, private/link-local/metadata IPs, redirects, and arbitrary port scanning.

## Product rules

The service is free. Operator-agent integration is optional. Public directory browsing must not require Telegram login. The platform is a discovery/configuration layer and must not relay all user traffic centrally.

Simulation credits are not cryptocurrency: no purchase, cash-out, or peer-to-peer transfer in the initial release. Rewards must be earned through verifiable, rate-limited contributions and recorded in an append-only, idempotent ledger. NFT distribution is deferred until the core platform is stable and legal review is complete.

## Next milestones

1. Add PostgreSQL connection pooling and real readiness checks.
2. Add a versioned migration runner and integration tests.
3. Implement signed Telegram init-data verification and short-lived sessions.
4. Implement public operator/server/service directory with strict DTO allowlists.
5. Implement protocol/client adapter registry with compatibility fixtures.
6. Implement real protocol-specific monitoring and privacy-preserving 24-hour aggregation.
7. Implement config generation, expiry, revocation, and client-specific export.
8. Add moderation and operator verification.
9. Add contribution rewards, abuse controls, and leaderboard.
10. Consider NFT claim integration only after the core platform is stable.
