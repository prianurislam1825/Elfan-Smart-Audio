import { env } from '../../config/env.js';
import { SERVICE_NAME, SERVICE_VERSION } from '../../config/service.js';

export type HealthCheckStatus = 'up' | 'down' | 'not_configured';

export interface HealthCheck {
  status: HealthCheckStatus;
  detail?: string;
}

export interface HealthReport {
  status: 'ok' | 'degraded';
  service: string;
  version: string;
  environment: string;
  timestamp: string;
  uptimeSeconds: number;
  checks: Record<string, HealthCheck>;
}

/**
 * Builds a liveness report from real process state only.
 *
 * Dependencies that are not implemented yet are reported as `not_configured`
 * instead of being faked as healthy. This endpoint is unauthenticated and must
 * never expose configuration values or secrets.
 */
export function buildHealthReport(now: Date = new Date()): HealthReport {
  const checks: Record<string, HealthCheck> = {
    process: { status: 'up', detail: `node ${process.version}` },
    database: { status: 'not_configured', detail: 'Introduced in Phase 3 (database & authentication)' },
    schoolApi: { status: 'not_configured', detail: 'Introduced in Phase 6 (school API integration)' },
  };

  const status: HealthReport['status'] = Object.values(checks).some((check) => check.status === 'down')
    ? 'degraded'
    : 'ok';

  return {
    status,
    service: SERVICE_NAME,
    version: SERVICE_VERSION,
    environment: env.nodeEnv,
    timestamp: now.toISOString(),
    uptimeSeconds: Math.round(process.uptime() * 1000) / 1000,
    checks,
  };
}
