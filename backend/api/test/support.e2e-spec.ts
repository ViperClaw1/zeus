import type { AddressInfo } from 'node:net';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { WebSocket } from 'ws';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { FakePhotoStorage, PHOTO_STORAGE } from '../src/stations/providers/photo-storage';

/** Spec support-chat: own tickets only (rule 3), clientId dedup, private photos, WS. */
describe('/support/tickets (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let wsUrl: string;
  let alice: string;
  let aliceId: string;
  let partner: string;
  let admin: string;
  let accountant: string;
  const storage = new FakePhotoStorage();
  const http = () => request(app.getHttpServer());
  const auth = (token: string) => ({ Authorization: `Bearer ${token}` });
  const id = () => crypto.randomUUID();
  const send = (token: string, ticket: string, fields: { clientId: string; text?: string }, photo?: Buffer) => {
    let req = http().post(`/v1/support/tickets/${ticket}/messages`).set(auth(token)).field('clientId', fields.clientId);
    if (fields.text !== undefined) req = req.field('text', fields.text);
    if (photo) req = req.attach('photo', photo, { filename: 'p.jpg', contentType: 'image/jpeg' });
    return req;
  };

  /** Socket with its messages collected; `next` waits for a matching one. */
  const connect = async (token: string, ticket: string) => {
    const ws = new WebSocket(`${wsUrl}/v1/ws/support/${ticket}`);
    const messages: { type: string; author?: string; message?: { text: string }; ticket?: { status: string } }[] = [];
    const closed = new Promise<number>((r) => ws.on('close', (code) => r(code)));
    ws.on('message', (d) => messages.push(JSON.parse(String(d)) as (typeof messages)[number]));
    await new Promise((r) => ws.on('open', r));
    ws.send(JSON.stringify({ type: 'auth', token }));
    const next = async (type: string) => {
      for (let i = 0; i < 50; i++) {
        const m = messages.find((x) => x.type === type);
        if (m) return m;
        await new Promise((r) => setTimeout(r, 100));
      }
      throw new Error(`no ${type}`);
    };
    return { ws, closed, next };
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PHOTO_STORAGE)
      .useValue(storage)
      .compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await moduleRef.get<Redis>(REDIS).flushdb();
    await app.listen(0);
    wsUrl = `ws://localhost:${(app.getHttpServer().address() as AddressInfo).port}`;
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    aliceId = (await prisma.user.create({ data: { phone: '+77005590001', role: 'client' } })).id;
    const partnerId = (await prisma.user.create({ data: { phone: '+77005590002', role: 'partner' } })).id;
    const jwt = app.get(JwtService);
    alice = await jwt.signAsync({ sub: aliceId, role: 'client' });
    partner = await jwt.signAsync({ sub: partnerId, role: 'partner' });
    admin = await jwt.signAsync({ sub: id(), role: 'admin' });
    accountant = await jwt.signAsync({ sub: id(), role: 'accountant' });
  });

  afterAll(() => app.close());

  it('one open ticket per user: 201 new, then 200 the same; foreign session → 404; admin cannot open', async () => {
    const first = (await http().post('/v1/support/tickets').set(auth(alice)).send({ topic: 'charging' }).expect(201))
      .body;
    expect(first).toMatchObject({ status: 'open', topic: 'charging', sessionId: null, rating: null, closedAt: null });
    const again = (await http().post('/v1/support/tickets').set(auth(alice)).send({ topic: 'payment' }).expect(200))
      .body;
    expect(again).toEqual(first);
    await http().post('/v1/support/tickets').set(auth(partner)).send({ sessionId: id() }).expect(404);
    await http().post('/v1/support/tickets').set(auth(admin)).send({}).expect(403);
    await http().post('/v1/support/tickets').set(auth(alice)).send({ topic: 'nope' }).expect(400);
  });

  it('messages: clientId retry → one message; nothing to send → 400; admin answers as operator', async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const clientId = id();
    const sent = (await send(alice, ticket.id, { clientId, text: 'Не начинается' }).expect(201)).body;
    expect(sent).toMatchObject({ clientId, author: 'user', text: 'Не начинается', hasPhoto: false });
    expect((await send(alice, ticket.id, { clientId, text: 'Не начинается' }).expect(201)).body).toEqual(sent);
    await send(alice, ticket.id, { clientId: id() }).expect(400);
    await send(admin, ticket.id, { clientId: id(), text: 'Проверяем' }).expect(201);
    const page = (await http().get(`/v1/support/tickets/${ticket.id}/messages`).set(auth(alice)).expect(200)).body;
    expect(page.items.map((m: { author: string; text: string }) => [m.author, m.text])).toEqual([
      ['operator', 'Проверяем'],
      ['user', 'Не начинается'],
    ]);
    expect(page.nextCursor).toBeNull();
  });

  it('photo: stored privately, owner and admin download it; wrong type → 400', async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const jpeg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
    const msg = (await send(alice, ticket.id, { clientId: id() }, jpeg).expect(201)).body;
    expect(msg).toMatchObject({ hasPhoto: true, text: null });
    expect([...storage.objects.keys()].some((k) => k.startsWith(`support/${ticket.id}/`))).toBe(true);
    const path = `/v1/support/tickets/${ticket.id}/messages/${msg.id}/photo`;
    const got = await http().get(path).set(auth(alice)).buffer(true).expect(200);
    expect(got.headers['content-type']).toBe('image/jpeg');
    expect(Buffer.compare(got.body as Buffer, jpeg)).toBe(0);
    await http().get(path).set(auth(admin)).expect(200);
    await http().get(path).set(auth(partner)).expect(404);
    await http()
      .post(`/v1/support/tickets/${ticket.id}/messages`)
      .set(auth(alice))
      .field('clientId', id())
      .attach('photo', Buffer.from('%PDF-1'), { filename: 'a.pdf', contentType: 'application/pdf' })
      .expect(400);
  });

  it('edit and delete own messages: text only, deleted stays as a stub, photo object removed, WS told', async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const m = (path: string) => `/v1/support/tickets/${ticket.id}/messages/${path}`;
    const owner = await connect(alice, ticket.id);
    await owner.next('ready');
    const text = (await send(alice, ticket.id, { clientId: id(), text: 'Станция 12' }).expect(201)).body;
    const edited = (await http().patch(m(text.id)).set(auth(alice)).send({ text: 'Станция 21' }).expect(200)).body;
    expect(edited).toMatchObject({ id: text.id, text: 'Станция 21', editedAt: expect.any(String), deletedAt: null });
    expect((await owner.next('message.updated')).message?.text).toBe('Станция 21');
    await http().patch(m(text.id)).set(auth(alice)).send({ text: '' }).expect(400);

    const operatorReply = (await send(admin, ticket.id, { clientId: id(), text: 'Смотрим' }).expect(201)).body;
    await http().patch(m(operatorReply.id)).set(auth(alice)).send({ text: 'x' }).expect(404);
    await http().delete(m(operatorReply.id)).set(auth(alice)).expect(404);
    await http().patch(m(text.id)).set(auth(partner)).send({ text: 'x' }).expect(404);
    await http().delete(m(text.id)).set(auth(partner)).expect(404);
    await http().delete(m(id())).set(auth(alice)).expect(404);

    const photo = (await send(alice, ticket.id, { clientId: id() }, Buffer.from([0xff, 0xd8, 0xff])).expect(201)).body;
    const key = [...storage.objects.keys()].at(-1)!;
    expect((await http().patch(m(photo.id)).set(auth(alice)).send({ text: 'x' }).expect(409)).body.code).toBe(
      'not_editable',
    );
    const deleted = (await http().delete(m(photo.id)).set(auth(alice)).expect(200)).body;
    expect(deleted).toMatchObject({ text: null, hasPhoto: false, deletedAt: expect.any(String) });
    expect(storage.objects.has(key)).toBe(false);
    await http()
      .get(m(`${photo.id}/photo`))
      .set(auth(alice))
      .expect(404);
    expect((await http().delete(m(photo.id)).set(auth(alice)).expect(200)).body).toEqual(deleted);
    expect((await http().patch(m(photo.id)).set(auth(alice)).send({ text: 'x' }).expect(409)).body.code).toBe(
      'not_editable',
    );
    const page = (await http().get(`/v1/support/tickets/${ticket.id}/messages`).set(auth(admin)).expect(200)).body;
    expect(page.items.find((x: { id: string }) => x.id === photo.id)).toEqual(deleted);
    owner.ws.close();
  });

  it("partner isolation: someone else's ticket is 404 everywhere; lists are own, admin sees all", async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const t = `/v1/support/tickets/${ticket.id}`;
    await http().get(t).set(auth(partner)).expect(404);
    await http().get(`${t}/messages`).set(auth(partner)).expect(404);
    await send(partner, ticket.id, { clientId: id(), text: 'x' }).expect(404);
    await http().post(`${t}/close`).set(auth(partner)).expect(404);
    await http().put(`${t}/rating`).set(auth(partner)).send({ rating: 5 }).expect(404);
    await http().get('/v1/support/tickets').set(auth(accountant)).expect(403);

    const own = (await http().post('/v1/support/tickets').set(auth(partner)).send({}).expect(201)).body;
    expect(own.topic).toBe('other');
    const mine = (await http().get('/v1/support/tickets').set(auth(partner)).expect(200)).body.items;
    expect(mine.map((x: { id: string }) => x.id)).toEqual([own.id]);
    const all = (await http().get('/v1/support/tickets').set(auth(admin)).expect(200)).body.items;
    expect(all.map((x: { id: string }) => x.id).sort()).toEqual([ticket.id, own.id].sort());
  });

  it('WS: owner and admin get messages, typing and the close; a stranger → 4403', async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const owner = await connect(alice, ticket.id);
    await owner.next('ready');
    const operator = await connect(admin, ticket.id);
    await operator.next('ready');
    expect(await (await connect(partner, ticket.id)).closed).toBe(4403);

    operator.ws.send(JSON.stringify({ type: 'typing' }));
    expect((await owner.next('typing')).author).toBe('operator');
    await send(admin, ticket.id, { clientId: id(), text: 'Перезапустили станцию' }).expect(201);
    expect((await owner.next('message.created')).message?.text).toBe('Перезапустили станцию');

    await http().post(`/v1/support/tickets/${ticket.id}/close`).set(auth(alice)).expect(200);
    expect((await operator.next('ticket.updated')).ticket?.status).toBe('closed');
    owner.ws.close();
    operator.ws.close();
  });

  it('closed: no new messages (a retry still answers), rating 1–5, a new ticket opens', async () => {
    const [ticket] = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    const t = `/v1/support/tickets/${ticket.id}`;
    const closed = (await http().post(`${t}/close`).set(auth(alice)).expect(200)).body;
    expect(closed).toMatchObject({ status: 'closed', closedAt: expect.any(String) });
    const messages = (await http().get(`${t}/messages`).set(auth(alice)).expect(200)).body.items;
    expect(messages[0]).toMatchObject({ author: 'system', text: 'Диалог завершён' });
    expect(messages.filter((m: { author: string }) => m.author === 'system')).toHaveLength(1);
    const user = messages.find((m: { author: string; clientId: string }) => m.author === 'user' && m.clientId);
    await send(alice, ticket.id, { clientId: user.clientId, text: 'повтор' }).expect(201);
    expect((await send(alice, ticket.id, { clientId: id(), text: 'ещё' }).expect(409)).body.code).toBe('ticket_closed');
    const own = `${t}/messages/${user.id}`;
    expect((await http().patch(own).set(auth(alice)).send({ text: 'x' }).expect(409)).body.code).toBe('ticket_closed');
    expect((await http().delete(own).set(auth(alice)).expect(409)).body.code).toBe('ticket_closed');

    await http().put(`${t}/rating`).set(auth(alice)).send({ rating: 6 }).expect(400);
    expect((await http().put(`${t}/rating`).set(auth(alice)).send({ rating: 4 }).expect(200)).body.rating).toBe(4);
    expect((await http().put(`${t}/rating`).set(auth(alice)).send({ rating: 5 }).expect(200)).body.rating).toBe(5);

    const fresh = (await http().post('/v1/support/tickets').set(auth(alice)).send({}).expect(201)).body;
    expect(fresh.id).not.toBe(ticket.id);
    const list = (await http().get('/v1/support/tickets').set(auth(alice)).expect(200)).body.items;
    expect(list.map((x: { id: string }) => x.id)).toEqual([fresh.id, ticket.id]);
    expect(
      (await http().put(`/v1/support/tickets/${fresh.id}/rating`).set(auth(alice)).send({ rating: 5 }).expect(409)).body
        .code,
    ).toBe('ticket_open');
  });

  it('admin list: author, subject, status filter, search, summary; admins only', async () => {
    const nurlanId = (
      await prisma.user.create({ data: { phone: '+77005590077', role: 'client', name: 'Нурлан Бакиров' } })
    ).id;
    const nurlan = await app.get(JwtService).signAsync({ sub: nurlanId, role: 'client' });
    const ticket = (await http().post('/v1/support/tickets').set(auth(nurlan)).send({}).expect(201)).body.id as string;
    await send(nurlan, ticket, { clientId: id() }, Buffer.from([0xff, 0xd8, 0xff])).expect(201);
    await send(nurlan, ticket, { clientId: id(), text: 'Шлагбаум не открывается' }).expect(201);
    await send(admin, ticket, { clientId: id(), text: 'Открываю' }).expect(201);

    for (const q of ['бакир', '590077']) {
      const page = await http()
        .get('/v1/admin/support/tickets')
        .query({ q, status: 'open' })
        .set(auth(admin))
        .expect(200);
      expect(page.body.items).toEqual([
        expect.objectContaining({
          id: ticket,
          subject: 'Шлагбаум не открывается',
          user: { id: nurlanId, phone: '+77005590077', name: 'Нурлан Бакиров', role: 'client' },
        }),
      ]);
    }
    const closed = await http()
      .get('/v1/admin/support/tickets')
      .query({ q: 'бакир', status: 'closed' })
      .set(auth(admin));
    expect(closed.body.items).toEqual([]);
    await http().get('/v1/admin/support/tickets').query({ status: 'new' }).set(auth(admin)).expect(400);
    await http().get(`/v1/admin/support/tickets/${ticket}`).set(auth(admin)).expect(200);
    await http().get(`/v1/admin/support/tickets/${id()}`).set(auth(admin)).expect(404);

    const summary = (await http().get('/v1/admin/support/summary').set(auth(admin)).expect(200)).body;
    const rated = await prisma.supportTicket.aggregate({ _avg: { rating: true }, _count: { rating: true } });
    expect(summary).toEqual({
      open: await prisma.supportTicket.count({ where: { status: 'open' } }),
      closed: await prisma.supportTicket.count({ where: { status: 'closed' } }),
      rating: rated._avg.rating === null ? null : Math.round(rated._avg.rating * 10) / 10,
      rated: rated._count.rating,
    });
    for (const token of [nurlan, partner, accountant]) {
      await http().get('/v1/admin/support/tickets').set(auth(token)).expect(403);
      await http().get('/v1/admin/support/summary').set(auth(token)).expect(403);
    }
  });

  it('the conversation goes with the account (DELETE /me cascade)', async () => {
    await prisma.user.delete({ where: { id: aliceId } });
    expect(await prisma.supportTicket.count({ where: { userId: aliceId } })).toBe(0);
  });
});
