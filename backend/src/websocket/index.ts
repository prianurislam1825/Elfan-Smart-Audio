import type { Server as HttpServer } from 'node:http';

import { Server } from 'socket.io';

import type { Logger } from '../config/logger.js';
import { SERVICE_NAME, SERVICE_VERSION } from '../config/service.js';

export interface SocketServerOptions {
  readonly allowedOrigins: readonly string[];
  readonly logger: Logger;
  readonly pingIntervalMs?: number;
  readonly pingTimeoutMs?: number;
}

export interface ServerHelloPayload {
  readonly service: string;
  readonly version: string;
  readonly socketId: string;
  readonly serverTime: string;
}

export interface ServerPongPayload {
  readonly serverTime: string;
  readonly echo: unknown;
}

/**
 * Attaches Socket.IO to the existing HTTP server.
 *
 * Phase 2 scope is the transport and connection lifecycle only: ELFAN TV and
 * ELFAN Admin authentication channels are added in Phase 3/4. Until then there
 * is no privileged event, so an unauthenticated socket cannot trigger anything.
 */
export function createSocketServer(httpServer: HttpServer, options: SocketServerOptions): Server {
  const io = new Server(httpServer, {
    serveClient: false,
    cors: {
      origin: [...options.allowedOrigins],
      credentials: true,
    },
    pingInterval: options.pingIntervalMs ?? 25_000,
    pingTimeout: options.pingTimeoutMs ?? 20_000,
  });

  io.on('connection', (socket) => {
    const log = options.logger.child({ socketId: socket.id });

    log.info('Socket.IO client connected', {
      transport: socket.conn.transport.name,
      origin: socket.handshake.headers.origin ?? null,
    });

    const hello: ServerHelloPayload = {
      service: SERVICE_NAME,
      version: SERVICE_VERSION,
      socketId: socket.id,
      serverTime: new Date().toISOString(),
    };
    socket.emit('server:hello', hello);

    socket.on('client:ping', (payload: unknown, ack?: unknown) => {
      const pong: ServerPongPayload = {
        serverTime: new Date().toISOString(),
        echo: payload ?? null,
      };

      if (typeof ack === 'function') {
        (ack as (response: ServerPongPayload) => void)(pong);
        return;
      }
      socket.emit('server:pong', pong);
    });

    socket.on('disconnect', (reason) => {
      log.info('Socket.IO client disconnected', { reason });
    });
  });

  return io;
}
