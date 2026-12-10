import type { Server } from 'node:http';
import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type Redis from 'ioredis';
import { WebSocket, WebSocketServer, type RawData } from 'ws';
import { REDIS } from '../infra/infra.module';

export const WS_PATH = '/v1/ws/stations';
const CHANNEL = 'rt:stations';
const AUTH_TIMEOUT_MS = 5_000;
const PING_MS = 30_000;

/** Server → client message; contract in spec stations-map, "WebSocket". */
export interface RealtimeMessage {
  type: string;
  [key: string]: unknown;
}

function tokenOf(data: RawData): string {
  try {
    const msg = JSON.parse(String(data)) as { type?: unknown; token?: unknown };
    return msg.type === 'auth' && typeof msg.token === 'string' ? msg.token : '';
  } catch {
    return '';
  }
}

/**
 * `/v1/ws/stations` (ADR-0012): plain `ws` on Nest's HTTP server. The client sends
 * `{type:'auth', token}` first (access JWT, any role) within 5 s, else close 4401.
 * Events go through Redis pub/sub, so every API replica pushes to its own sockets.
 * ponytail: the token is checked once; an expired one keeps the socket until
 * reconnect — statuses are not personal data.
 */
@Injectable()
export class RealtimeService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(RealtimeService.name);
  private readonly wss = new WebSocketServer({ noServer: true, maxPayload: 4096 });
  private readonly clients = new Set<WebSocket>();
  private readonly alive = new WeakSet<WebSocket>();
  private sub?: Redis;
  private ping?: NodeJS.Timeout;

  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    private readonly jwt: JwtService,
    private readonly host: HttpAdapterHost,
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    this.sub = this.redis.duplicate();
    this.sub.on('message', (_channel: string, msg: string) => {
      for (const ws of this.clients) ws.send(msg);
    });
    await this.sub.subscribe(CHANNEL);
    const server = this.host.httpAdapter.getHttpServer() as Server;
    server.on('upgrade', (req, socket, head) => {
      if (new URL(req.url ?? '/', 'http://localhost').pathname !== WS_PATH) return socket.destroy();
      this.wss.handleUpgrade(req, socket, head, (ws) => this.accept(ws));
    });
    // Drop dead peers (mobile network gone without FIN); also keeps proxies from idling out.
    this.ping = setInterval(() => {
      for (const ws of this.wss.clients) {
        if (!this.alive.has(ws)) ws.terminate();
        else {
          this.alive.delete(ws);
          ws.ping();
        }
      }
    }, PING_MS);
  }

  async onModuleDestroy(): Promise<void> {
    clearInterval(this.ping);
    for (const ws of this.wss.clients) ws.close(1001, 'shutdown');
    await this.sub?.quit();
  }

  /** To every connected client of every replica. */
  async publish(msg: RealtimeMessage): Promise<void> {
    await this.redis.publish(CHANNEL, JSON.stringify(msg));
  }

  private accept(ws: WebSocket): void {
    this.alive.add(ws);
    ws.on('pong', () => this.alive.add(ws));
    const timer = setTimeout(() => ws.close(4401, 'unauthorized'), AUTH_TIMEOUT_MS);
    ws.on('close', () => {
      clearTimeout(timer);
      this.clients.delete(ws);
    });
    ws.once('message', (data) => {
      clearTimeout(timer);
      this.jwt.verifyAsync(tokenOf(data)).then(
        () => {
          if (ws.readyState !== WebSocket.OPEN) return;
          this.clients.add(ws);
          ws.send(JSON.stringify({ type: 'ready' }));
        },
        () => ws.close(4401, 'unauthorized'),
      );
    });
    ws.on('error', (e) => this.logger.warn(`ws: ${e.message}`));
  }
}
