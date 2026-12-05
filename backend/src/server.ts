/**
 * Process entry point.
 *
 * The application is imported dynamically so an invalid environment produces a
 * readable message instead of an unhandled module-load stack trace.
 */
function isEnvValidationError(error: unknown): error is { issues: readonly string[] } {
  if (typeof error !== 'object' || error === null) {
    return false;
  }
  const candidate = error as { name?: unknown; issues?: unknown };
  return candidate.name === 'EnvValidationError' && Array.isArray(candidate.issues);
}

try {
  const { startServer } = await import('./bootstrap.js');
  await startServer();
} catch (error) {
  if (isEnvValidationError(error)) {
    console.error('ELFAN Core failed to start: invalid environment configuration.');
    for (const issue of error.issues) {
      console.error(`  - ${issue}`);
    }
    console.error('Fix backend/.env (see backend/.env.example) and try again.');
  } else {
    console.error('ELFAN Core failed to start:', error);
  }
  process.exitCode = 1;
}
