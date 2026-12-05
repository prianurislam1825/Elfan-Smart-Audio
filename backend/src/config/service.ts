import { readFileSync } from 'node:fs';

/**
 * Service identity and API constants.
 *
 * The version is read from backend/package.json so it never drifts.
 * Path resolution works from both `src/config/` (tsx/dev) and `dist/config/` (build).
 */
export const SERVICE_NAME = 'elfan-core';

export const API_PREFIX = '/api';
export const API_VERSION = 'v1';

function readServiceVersion(): string {
  try {
    const packageJsonUrl = new URL('../../package.json', import.meta.url);
    const packageJson = JSON.parse(readFileSync(packageJsonUrl, 'utf8')) as { version?: unknown };
    return typeof packageJson.version === 'string' && packageJson.version.length > 0
      ? packageJson.version
      : '0.0.0';
  } catch {
    return '0.0.0';
  }
}

export const SERVICE_VERSION = readServiceVersion();
