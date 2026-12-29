import type { SupportMessage, SupportTicket } from '@prisma/client';
import type { PushService } from '../push/push.service';
import type { RealtimeService } from '../realtime/realtime.service';
import { FakePhotoStorage } from '../stations/providers/photo-storage';
import type { SupportRepository } from './support.repository';
import { SupportService } from './support.service';

const ticket = (over: Partial<SupportTicket> = {}): SupportTicket => ({
  id: 't1',
  userId: 'u1',
  openUserId: 'u1',
  status: 'open',
  topic: 'other',
  sessionId: null,
  rating: null,
  createdAt: new Date(0),
  closedAt: null,
  lastMessageAt: null,
  ...over,
});

const message = (over: Partial<SupportMessage> = {}): SupportMessage => ({
  id: 'm1',
  ticketId: 't1',
  author: 'user',
  clientId: 'c1',
  text: 'hi',
  photoKey: null,
  createdAt: new Date(0),
  editedAt: null,
  deletedAt: null,
  ...over,
});

describe('SupportService', () => {
  const client = { id: 'u1', role: 'client' as const };
  let repo: jest.Mocked<
    Pick<SupportRepository, 'find' | 'byClientId' | 'addMessage' | 'close' | 'rate' | 'message' | 'change'>
  >;
  let realtime: { publish: jest.Mock; route: jest.Mock };
  let push: { notify: jest.Mock };
  let storage: FakePhotoStorage;
  let service: SupportService;

  beforeEach(() => {
    repo = {
      find: jest.fn().mockResolvedValue(ticket()),
      byClientId: jest.fn().mockResolvedValue(null),
      addMessage: jest.fn().mockResolvedValue(message()),
      close: jest.fn(),
      rate: jest.fn(),
      message: jest.fn().mockResolvedValue(message()),
      change: jest.fn(),
    };
    realtime = { publish: jest.fn().mockResolvedValue(undefined), route: jest.fn() };
    push = { notify: jest.fn().mockResolvedValue(undefined) };
    storage = new FakePhotoStorage();
    service = new SupportService(
      repo as unknown as SupportRepository,
      realtime as unknown as RealtimeService,
      push as unknown as PushService,
      storage,
    );
  });

  it('a client sees only own tickets, an admin all', async () => {
    await service.get(client, 't1');
    expect(repo.find).toHaveBeenLastCalledWith('u1', 't1');
    await service.get({ id: 'a1', role: 'admin' }, 't1');
    expect(repo.find).toHaveBeenLastCalledWith(null, 't1');
    repo.find.mockResolvedValue(null);
    await expect(service.get(client, 't1')).rejects.toMatchObject({ code: 'not_found' });
  });

  it('send: the same clientId returns the first message, even on a closed ticket', async () => {
    repo.find.mockResolvedValue(ticket({ status: 'closed' }));
    repo.byClientId.mockResolvedValue(message());
    expect((await service.send(client, 't1', { clientId: 'c1', text: 'hi' }, undefined)).id).toBe('m1');
    expect(repo.addMessage).not.toHaveBeenCalled();
  });

  it('send: author by role, published to the channel', async () => {
    await service.send({ id: 'a1', role: 'admin' }, 't1', { clientId: 'c2', text: 'ok' }, undefined);
    expect(repo.addMessage).toHaveBeenCalledWith(expect.objectContaining({ author: 'operator', clientId: 'c2' }));
    expect(realtime.publish).toHaveBeenCalledWith('support:t1', expect.objectContaining({ type: 'message.created' }));
  });

  it('send: an operator reply pushes the owner once per message, a user message does not', async () => {
    await service.send(client, 't1', { clientId: 'c2', text: 'hi' }, undefined);
    expect(push.notify).not.toHaveBeenCalled();
    repo.addMessage.mockResolvedValue(message({ id: 'm2', author: 'operator' }));
    push.notify.mockRejectedValue(new Error('redis down'));
    expect((await service.send({ id: 'a1', role: 'admin' }, 't1', { clientId: 'c3', text: 'ok' }, undefined)).id).toBe(
      'm2',
    );
    expect(push.notify).toHaveBeenCalledWith('u1', { kind: 'support_reply', ticketId: 't1' }, 'support.m2');
  });

  it('send: closed → 409, empty → 400, a non-image → 400', async () => {
    await expect(service.send(client, 't1', { clientId: 'c2' }, undefined)).rejects.toMatchObject({
      code: 'validation_failed',
    });
    const pdf = { buffer: Buffer.from('%PDF'), mimetype: 'application/pdf' };
    await expect(service.send(client, 't1', { clientId: 'c2' }, pdf)).rejects.toMatchObject({
      code: 'unsupported_photo',
    });
    repo.find.mockResolvedValue(ticket({ status: 'closed' }));
    await expect(service.send(client, 't1', { clientId: 'c2', text: 'x' }, undefined)).rejects.toMatchObject({
      code: 'ticket_closed',
    });
  });

  it('send: closed in between → the uploaded photo is removed', async () => {
    repo.addMessage.mockResolvedValue(null);
    const jpeg = { buffer: Buffer.from([0xff, 0xd8]), mimetype: 'image/jpeg' };
    await expect(service.send(client, 't1', { clientId: 'c2' }, jpeg)).rejects.toMatchObject({
      code: 'ticket_closed',
    });
    expect(storage.objects.size).toBe(0);
  });

  it('close twice: one system message, the second answers with the closed ticket', async () => {
    const closed = ticket({ status: 'closed', openUserId: null, closedAt: new Date(1) });
    repo.close.mockResolvedValueOnce({ ticket: closed, message: message({ author: 'system' }) });
    expect((await service.close(client, 't1')).status).toBe('closed');
    expect(realtime.publish).toHaveBeenCalledTimes(2);
    repo.close.mockResolvedValueOnce(null);
    repo.find.mockResolvedValue(closed);
    expect((await service.close(client, 't1')).status).toBe('closed');
    expect(realtime.publish).toHaveBeenCalledTimes(2);
  });

  it('rating only after close', async () => {
    await expect(service.rate(client, 't1', 5)).rejects.toMatchObject({ code: 'ticket_open' });
    repo.find.mockResolvedValue(ticket({ status: 'closed' }));
    repo.rate.mockResolvedValue(ticket({ status: 'closed', rating: 5 }));
    expect((await service.rate(client, 't1', 5)).rating).toBe(5);
  });

  it('edit: own text message of an open ticket; the channel hears message.updated', async () => {
    repo.change.mockResolvedValue(message({ text: 'new', editedAt: new Date(1) }));
    expect(await service.edit(client, 't1', 'm1', 'new')).toMatchObject({
      text: 'new',
      editedAt: new Date(1).toISOString(),
    });
    expect(repo.change).toHaveBeenCalledWith('t1', 'm1', { text: 'new', editedAt: expect.any(Date) });
    expect(realtime.publish).toHaveBeenCalledWith('support:t1', expect.objectContaining({ type: 'message.updated' }));
  });

  it('edit: not own → 404, a photo or deleted → not_editable, closed → ticket_closed', async () => {
    const admin = { id: 'a1', role: 'admin' as const };
    await expect(service.edit(admin, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'not_found' });
    repo.message.mockResolvedValueOnce(null);
    await expect(service.edit(client, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'not_found' });
    repo.message.mockResolvedValueOnce(message({ photoKey: 'support/t1/p.jpg' }));
    await expect(service.edit(client, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'not_editable' });
    repo.message.mockResolvedValueOnce(message({ deletedAt: new Date(1) }));
    await expect(service.edit(client, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'not_editable' });
    repo.find.mockResolvedValueOnce(ticket({ status: 'closed' }));
    await expect(service.edit(client, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'ticket_closed' });
    repo.change.mockResolvedValueOnce(null); // closed between the check and the update
    await expect(service.edit(client, 't1', 'm1', 'x')).rejects.toMatchObject({ code: 'ticket_closed' });
    expect(realtime.publish).not.toHaveBeenCalled();
  });

  it('delete: text and photo go, the object too; a repeat answers the deleted message', async () => {
    await storage.put('support/t1/p.jpg', Buffer.from([0xff]));
    repo.message.mockResolvedValue(message({ photoKey: 'support/t1/p.jpg' }));
    repo.change.mockResolvedValue(message({ text: null, deletedAt: new Date(1) }));
    expect(await service.delete(client, 't1', 'm1')).toMatchObject({ text: null, hasPhoto: false });
    expect(repo.change).toHaveBeenCalledWith('t1', 'm1', { text: null, photoKey: null, deletedAt: expect.any(Date) });
    expect(storage.objects.size).toBe(0);
    expect(realtime.publish).toHaveBeenCalledWith('support:t1', expect.objectContaining({ type: 'message.updated' }));

    repo.message.mockResolvedValue(message({ text: null, deletedAt: new Date(1) }));
    expect((await service.delete(client, 't1', 'm1')).deletedAt).toBe(new Date(1).toISOString());
    expect(repo.change).toHaveBeenCalledTimes(1);
  });

  it('delete: closed meanwhile → ticket_closed, the photo stays', async () => {
    await storage.put('support/t1/p.jpg', Buffer.from([0xff]));
    repo.message.mockResolvedValue(message({ photoKey: 'support/t1/p.jpg' }));
    repo.change.mockResolvedValue(null);
    await expect(service.delete(client, 't1', 'm1')).rejects.toMatchObject({ code: 'ticket_closed' });
    expect(storage.objects.size).toBe(1);
  });
});
