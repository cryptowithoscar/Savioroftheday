CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 telegram_id BIGINT UNIQUE,
 username TEXT,
 role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user','operator','moderator','admin')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS operators (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 owner_user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
 display_name TEXT NOT NULL,
 verification_status TEXT NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending','verified','rejected','suspended')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS servers (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 operator_id UUID NOT NULL REFERENCES operators(id) ON DELETE CASCADE,
 name TEXT NOT NULL,
 hostname TEXT,
 country_code CHAR(2),
 region TEXT,
 publication_status TEXT NOT NULL DEFAULT 'draft' CHECK (publication_status IN ('draft','published','suspended')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS protocols (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 identifier TEXT NOT NULL UNIQUE,
 display_name TEXT NOT NULL,
 category TEXT NOT NULL,
 enabled BOOLEAN NOT NULL DEFAULT false
);
CREATE TABLE IF NOT EXISTS client_apps (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 identifier TEXT NOT NULL UNIQUE,
 display_name TEXT NOT NULL,
 platform TEXT NOT NULL,
 enabled BOOLEAN NOT NULL DEFAULT false
);
CREATE TABLE IF NOT EXISTS client_compatibility (
 client_id UUID NOT NULL REFERENCES client_apps(id) ON DELETE CASCADE,
 protocol_id UUID NOT NULL REFERENCES protocols(id) ON DELETE CASCADE,
 supported BOOLEAN NOT NULL DEFAULT false,
 min_client_version TEXT,
 adapter_version TEXT,
 tested_at TIMESTAMPTZ,
 PRIMARY KEY (client_id, protocol_id)
);
CREATE TABLE IF NOT EXISTS services (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 server_id UUID NOT NULL REFERENCES servers(id) ON DELETE CASCADE,
 protocol_id UUID NOT NULL REFERENCES protocols(id) ON DELETE RESTRICT,
 name TEXT NOT NULL,
 publication_status TEXT NOT NULL DEFAULT 'draft' CHECK (publication_status IN ('draft','published','suspended')),
 health_status TEXT NOT NULL DEFAULT 'unknown' CHECK (health_status IN ('unknown','healthy','degraded','unhealthy')),
 configuration_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Encrypt credentials in the application; encryption keys must live outside PostgreSQL.
CREATE TABLE IF NOT EXISTS service_credentials (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
 credential_reference TEXT NOT NULL,
 encrypted_value BYTEA NOT NULL,
 encryption_version TEXT NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS health_checks (
 id BIGSERIAL PRIMARY KEY,
 service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
 check_type TEXT NOT NULL,
 status TEXT NOT NULL CHECK (status IN ('success','failure','unknown')),
 latency_ms INTEGER CHECK (latency_ms IS NULL OR latency_ms >= 0),
 checked_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS health_checks_service_time_idx ON health_checks(service_id, checked_at DESC);
CREATE TABLE IF NOT EXISTS usage_metrics (
 id BIGSERIAL PRIMARY KEY,
 service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
 period_start TIMESTAMPTZ NOT NULL,
 period_seconds INTEGER NOT NULL CHECK (period_seconds > 0),
 session_count BIGINT NOT NULL DEFAULT 0 CHECK (session_count >= 0),
 aggregate_bytes BIGINT NOT NULL DEFAULT 0 CHECK (aggregate_bytes >= 0),
 source_type TEXT NOT NULL,
 UNIQUE(service_id, period_start, period_seconds, source_type)
);
CREATE TABLE IF NOT EXISTS config_issuances (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
 client_id UUID NOT NULL REFERENCES client_apps(id) ON DELETE RESTRICT,
 adapter_version TEXT NOT NULL,
 issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 expires_at TIMESTAMPTZ,
 revoked_at TIMESTAMPTZ
);
CREATE TABLE IF NOT EXISTS reports (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 reporter_id UUID REFERENCES users(id) ON DELETE SET NULL,
 service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
 category TEXT NOT NULL,
 description TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','reviewing','resolved','dismissed')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS reward_wallets (
 user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 balance BIGINT NOT NULL DEFAULT 0 CHECK (balance >= 0),
 lifetime_earned BIGINT NOT NULL DEFAULT 0 CHECK (lifetime_earned >= 0),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS reward_transactions (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
 amount BIGINT NOT NULL CHECK (amount <> 0),
 transaction_type TEXT NOT NULL,
 source_reference TEXT NOT NULL,
 idempotency_key TEXT NOT NULL UNIQUE,
 description TEXT NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS services_public_idx ON services(publication_status, health_status);
CREATE INDEX IF NOT EXISTS servers_public_idx ON servers(publication_status, country_code);
CREATE INDEX IF NOT EXISTS usage_metrics_period_idx ON usage_metrics(period_start DESC);
CREATE INDEX IF NOT EXISTS reward_transactions_user_time_idx ON reward_transactions(user_id, created_at DESC);
