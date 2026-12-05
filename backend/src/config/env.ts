import dotenv from 'dotenv';
import { z } from 'zod';

import { SERVICE_NAME, SERVICE_VERSION } from './service.js';

dotenv.config();

export const NODE_ENVIRONMENTS = ['development', 'test', 'production'] as const;
export type NodeEnvironment = (typeof NODE_ENVIRONMENTS)[number];

export const LOG_LEVELS = ['debug', 'info', 'warn', 'error'] as const;
export type LogLevel = (typeof LOG_LEVELS)[number];

export class EnvValidationError extends Error {
  readonly issues: readonly string[];

  constructor(issues: readonly string[]) {
    super(`Invalid environment configuration:\n${issues.map((issue) => `  - ${issue}`).join('\n')}`);
    this.name = 'EnvValidationError';
    this.issues = issues;
  }
}

const rawEnvSchema = z.object({
  NODE_ENV: z.enum(NODE_ENVIRONMENTS).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  HOST: z.string().trim().min(1).default('0.0.0.0'),
  CORS_ORIGINS: z.string().default(''),
  LOG_LEVEL: z.enum(LOG_LEVELS).optional(),
});

export interface AppEnv {
  readonly nodeEnv: NodeEnvironment;
  readonly isDevelopment: boolean;
  readonly isProduction: boolean;
  readonly isTest: boolean;
  readonly port: number;
  readonly host: string;
  /** Normalized and de-duplicated CORS origins. Empty means "no browser origin allowed". */
  readonly corsOrigins: readonly string[];
  readonly logLevel: LogLevel;
  readonly serviceName: string;
  readonly serviceVersion: string;
}

interface ParsedCorsOrigins {
  readonly origins: readonly string[];
  readonly issues: readonly string[];
}

export function parseCorsOrigins(value: string): ParsedCorsOrigins {
  const rawEntries = value
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);

  const origins: string[] = [];
  const issues: string[] = [];

  for (const entry of rawEntries) {
    try {
      const normalized = new URL(entry).origin;
      if (!origins.includes(normalized)) {
        origins.push(normalized);
      }
    } catch {
      issues.push(`CORS_ORIGINS contains invalid origin: "${entry}"`);
    }
  }

  return { origins, issues };
}

export function loadEnv(source: NodeJS.ProcessEnv = process.env): AppEnv {
  const parsed = rawEnvSchema.safeParse(source);

  if (!parsed.success) {
    throw new EnvValidationError(
      parsed.error.issues.map((issue) => {
        const path = issue.path.map((segment) => String(segment)).join('.');
        return `${path.length > 0 ? path : 'env'}: ${issue.message}`;
      }),
    );
  }

  const { issues, origins } = parseCorsOrigins(parsed.data.CORS_ORIGINS);
  if (issues.length > 0) {
    throw new EnvValidationError(issues);
  }

  const nodeEnv = parsed.data.NODE_ENV;
  const defaultLogLevel: LogLevel = nodeEnv === 'production' ? 'info' : 'debug';

  return {
    nodeEnv,
    isDevelopment: nodeEnv === 'development',
    isProduction: nodeEnv === 'production',
    isTest: nodeEnv === 'test',
    port: parsed.data.PORT,
    host: parsed.data.HOST,
    corsOrigins: origins,
    logLevel: parsed.data.LOG_LEVEL ?? defaultLogLevel,
    serviceName: SERVICE_NAME,
    serviceVersion: SERVICE_VERSION,
  };
}

/** Validated, immutable environment for the running process. */
export const env: AppEnv = loadEnv();
