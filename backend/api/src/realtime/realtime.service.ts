import type { Server } from 'node:http';
import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type Redis from 'ioredis';
import { WebSocket, WebSocketServer, type RawData } from 'ws';
import type { Role } from '@prisma/client';
import { REDIS } from '../infra/infra.module';

const PREFIX = 'rt:';
const AUTH_TIMEOUT_MS = 5_000;
const PING_MS = 30_000;

/** Server → client message; contracts in the specs (stations-map, charging-session). */
export interface RealtimeMessage {
  type: string;
  [key: string]: unknown;
}

export interface WsUser {
  sub: string;
  role: Role;
}

/** A path → its channel, and who may listen (e.g. only the session's owner). */
interface Route {
  path: RegExp;
  channel: (match: RegExpMatchArray) => string;
  allow: (user: WsUser, match: RegExpMatchArray) => Promise<boolean>;
  /** Also gets the user's own events (`user:<id>`, e.g. `wallet.changed`). */
  personal?: boolean;
  /** Client → server after auth (e.g. support `typing`); without it the server ignores them. */
  onMessage?: (user: WsUser, match: RegExpMatchArray, msg: { type?: unknown }) => void;
}

function parse(data: RawData): { type?: unknown } | null {
  try {
    const msg: unknown = JSON.parse(String(data));
    return typeof msg === 'object' && msg !== null ? msg : null;
  } catch {
    return null;
  }
}

function tokenOf(data: RawData): string {
  const msg = parse(data) as { type?: unknown; token?: unknown } | null;
  return msg?.type === 'auth' && typeof msg.token === 'string' ? msg.token : '';
}

/**
 * Realtime for clients (ADR-0012): plain `ws` on Nest's HTTP server, one path
 * per channel (`/v1/ws/stations`, `/v1/ws/sessions/{id}`). The client sends
 * `{type:'auth', token}` first (access JWT) within 5 s, else close 4401; a
 * channel it may not read → 4403. Events go through Redis pub/sub (`rt:<channel>`),
 * so every API replica pushes to its own sockets.
 * ponytail: the token is checked once; an expired one keeps the socket until reconnect.
 */
@Injectable()
export class RealtimeService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(RealtimeService.name);
  private readonly wss = new WebSocketServer({ noServer: true, maxPayload: 4096 });
  private readonly channels = new Map<string, Set<WebSocket>>();
  private readonly alive = new WeakSet<WebSocket>();
  private readonly routes: Route[] = [
    // Statuses are public to every signed-in role (spec stations-map).
    // The apps keep this socket open all the time, so it carries the user's own events too.
    { path: /^\/v1\/ws\/stations$/, channel: () => 'stations', allow: () => Promise.resolve(true), personal: true },
  ];
  private sub?: Redis;
  private ping?: NodeJS.Timeout;

  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    private readonly jwt: JwtService,
    private readonly host: HttpAdapterHost,
  ) {}

  /** Domain modules add their paths in onModuleInit (before the server listens). */
  route(r: Route): void {
    this.routes.push(r);
  }

  async onApplicationBootstrap(): Promise<void> {
    this.sub = this.redis.duplicate();
    this.sub.on('pmessage', (_pattern: string, channel: string, msg: string) => {
      for (const ws of this.channels.get(channel.slice(PREFIX.length)) ?? []) ws.send(msg);
    });
    await this.sub.psubscribe(`${PREFIX}*`);
    const server = this.host.httpAdapter.getHttpServer() as Server;
    server.on('upgrade', (req, socket, head) => {
      const path = new URL(req.url ?? '/', 'http://localhost').pathname;
      const found = this.routes.map((r) => [r, path.match(r.path)] as const).find(([, m]) => m);
      if (!found) return socket.destroy();
      this.wss.handleUpgrade(req, socket, head, (ws) => this.accept(ws, found[0], found[1]!));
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

  /** To every client of `channel` on every replica. */
  async publish(channel: string, msg: RealtimeMessage): Promise<void> {
    await this.redis.publish(`${PREFIX}${channel}`, JSON.stringify(msg));
  }

  /**
   * `wallet.changed` to the owner's open apps (spec wallet-payments): a hint to
   * reread GET /wallet. Call it after COMMIT. Never awaited and never throws:
   * the money is already posted, Redis being down must not fail or delay it.
   */
  walletChanged(userId: string): void {
    this.publish(`user:${userId}`, { type: 'wallet.changed' }).catch((e: unknown) => this.logger.warn(e));
  }

  private accept(ws: WebSocket, route: Route, match: RegExpMatchArray): void {
    this.alive.add(ws);
    ws.on('pong', () => this.alive.add(ws));
    const timer = setTimeout(() => ws.close(4401, 'unauthorized'), AUTH_TIMEOUT_MS);
    ws.on('close', () => clearTimeout(timer));
    ws.once('message', (data) => {
      clearTimeout(timer);
      void this.authorize(ws, data, route, match);
    });
    ws.on('error', (e) => this.logger.warn(`ws: ${e.message}`));
  }

  private async authorize(ws: WebSocket, data: RawData, route: Route, match: RegExpMatchArray): Promise<void> {
    let user: WsUser;
    try {
      user = await this.jwt.verifyAsync<WsUser>(tokenOf(data));
    } catch {
      return ws.close(4401, 'unauthorized');
    }
    if (!(await route.allow(user, match).catch(() => false))) return ws.close(4403, 'forbidden');
    if (ws.readyState !== WebSocket.OPEN) return;
    this.join(ws, route.channel(match));
    if (route.personal) this.join(ws, `user:${user.sub}`);
    ws.send(JSON.stringify({ type: 'ready' }));
    const { onMessage } = route;
    if (onMessage)
      ws.on('message', (raw) => {
        const msg = parse(raw);
        if (msg) onMessage(user, match, msg);
      });
  }

  private join(ws: WebSocket, channel: string): void {
    const set = this.channels.get(channel) ?? new Set<WebSocket>();
    this.channels.set(channel, set.add(ws));
    ws.on('close', () => {
      set.delete(ws);
      if (!set.size && this.channels.get(channel) === set) this.channels.delete(channel);
    });
  }
}
