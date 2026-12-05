import { env, type LogLevel } from './env.js';

const levelPriority: Record<LogLevel, number> = {
  debug: 10,
  info: 20,
  warn: 30,
  error: 40,
};

export type LogContext = Record<string, unknown>;

export interface Logger {
  readonly level: LogLevel;
  debug(message: string, context?: LogContext): void;
  info(message: string, context?: LogContext): void;
  warn(message: string, context?: LogContext): void;
  error(message: string, context?: LogContext): void;
  child(context: LogContext): Logger;
}

export interface SerializableError {
  readonly name: string;
  readonly message: string;
  readonly stack?: string;
}

export function serializeError(error: unknown): SerializableError {
  if (error instanceof Error) {
    return {
      name: error.name,
      message: error.message,
      ...(env.isProduction ? {} : { stack: error.stack }),
    };
  }
  return { name: 'UnknownError', message: String(error) };
}

function safeStringify(value: unknown): string {
  try {
    return JSON.stringify(value);
  } catch {
    return '"[unserializable]"';
  }
}

function formatPretty(entry: {
  timestamp: string;
  level: LogLevel;
  message: string;
  fields: LogContext;
}): string {
  const line = `${entry.timestamp} ${entry.level.toUpperCase().padEnd(5)} ${entry.message}`;
  const fieldKeys = Object.keys(entry.fields);
  return fieldKeys.length === 0 ? line : `${line} ${safeStringify(entry.fields)}`;
}

function createLogger(minLevel: LogLevel, baseContext: LogContext = {}): Logger {
  const threshold = levelPriority[minLevel];

  const emit = (level: LogLevel, message: string, context?: LogContext): void => {
    if (levelPriority[level] < threshold) {
      return;
    }

    const fields: LogContext = { ...baseContext, ...context };
    const timestamp = new Date().toISOString();

    const line = env.isProduction
      ? safeStringify({ timestamp, level, message, ...fields })
      : formatPretty({ timestamp, level, message, fields });

    if (level === 'error') {
      console.error(line);
      return;
    }
    if (level === 'warn') {
      console.warn(line);
      return;
    }
    console.log(line);
  };

  return {
    level: minLevel,
    debug: (message, context) => emit('debug', message, context),
    info: (message, context) => emit('info', message, context),
    warn: (message, context) => emit('warn', message, context),
    error: (message, context) => emit('error', message, context),
    child: (context) => createLogger(minLevel, { ...baseContext, ...context }),
  };
}

export const logger: Logger = createLogger(env.logLevel);
