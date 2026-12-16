import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { FakePhotoStorage, PHOTO_STORAGE } from '../src/stations/providers/photo-storage';

const PDF = Buffer.from('%PDF-1.7\n%test\n');

/** Spec partner-mode «Договор и условия»: private PDFs, uploaded by the admin, read only by their partner. */
describe('partner documents (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  const storage = new FakePhotoStorage();
  let admin: string;
  let partnerA: string;
  let partnerAId: string;
  let partnerB: string;
  let clientId: string;
  let client: string;

  const as = (token: string) => ({
    get: (path: string) => request(app.getHttpServer()).get(`/v1${path}`).set('Authorization', `Bearer ${token}`),
    delete: (path: string) => request(app.getHttpServer()).delete(`/v1${path}`).set('Authorization', `Bearer ${token}`),
  });
  const upload = (partnerId: string, title: string | null, file: Buffer | null) => {
    let req = request(app.getHttpServer())
      .post(`/v1/admin/partners/${partnerId}/documents`)
      .set('Authorization', `Bearer ${admin}`);
    if (title !== null) req = req.field('title', title);
    if (file) req = req.attach('file', file, { filename: 'd.pdf', contentType: 'application/pdf' });
    return req;
  };
  const binary = (res: request.Response, cb: (e: Error | null, body: Buffer) => void) => {
    const chunks: Buffer[] = [];
    const raw = res as unknown as NodeJS.ReadableStream; // supertest passes the raw Node response
    raw.on('data', (c: Buffer) => chunks.push(c));
    raw.on('end', () => cb(null, Buffer.concat(chunks)));
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PHOTO_STORAGE)
      .useValue(storage)
      .compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    const user = (phone: string, role: 'admin' | 'partner' | 'client') => prisma.user.create({ data: { phone, role } });
    const [adm, a, b, driver] = await Promise.all([
      user('+77005600001', 'admin'),
      user('+77005600002', 'partner'),
      user('+77005600003', 'partner'),
      user('+77005600004', 'client'),
    ]);
    const jwt = app.get(JwtService);
    partnerAId = a.id;
    clientId = driver.id;
    admin = await jwt.signAsync({ sub: adm.id, role: 'admin' });
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
  });

  afterAll(() => app.close());

  it('admin uploads a PDF (private key, audited); the partner lists and downloads it', async () => {
    const doc = (await upload(partnerAId, 'Договор № 18/07-24', PDF).expect(201)).body;
    expect(doc).toMatchObject({ title: 'Договор № 18/07-24', sizeBytes: PDF.length });
    const [key] = [...storage.objects.keys()];
    expect(key).toMatch(new RegExp(`^partners/${partnerAId}/[0-9a-f-]{36}\\.pdf$`)); // not under public stations/
    expect(await prisma.auditLog.count({ where: { entityId: partnerAId, action: 'document.add' } })).toBe(1);

    expect((await as(partnerA).get('/partner/documents').expect(200)).body).toEqual([doc]);
    expect((await as(admin).get(`/admin/partners/${partnerAId}/documents`).expect(200)).body).toEqual([doc]);
    const file = await as(partnerA).get(`/partner/documents/${doc.id}`).buffer(true).parse(binary).expect(200);
    expect(file.headers['content-type']).toBe('application/pdf');
    expect(file.body).toEqual(PDF);
  });

  it('not a PDF, no file, no title → 400; not a partner → 404', async () => {
    expect((await upload(partnerAId, 'X', Buffer.from('<html>')).expect(400)).body.code).toBe('unsupported_document');
    expect((await upload(partnerAId, 'X', null).expect(400)).body.code).toBe('unsupported_document');
    await upload(partnerAId, null, PDF).expect(400);
    await upload(clientId, 'X', PDF).expect(404);
    await as(admin).get(`/admin/partners/${crypto.randomUUID()}/documents`).expect(404);
    expect(storage.objects.size).toBe(1);
  });

  it("another partner neither sees nor downloads A's document; client 403 (rule 3)", async () => {
    const [doc] = (await as(partnerA).get('/partner/documents').expect(200)).body as { id: string }[];
    expect((await as(partnerB).get('/partner/documents').expect(200)).body).toEqual([]);
    await as(partnerB).get(`/partner/documents/${doc!.id}`).expect(404);
    await as(client).get('/partner/documents').expect(403);
    await as(partnerA).get(`/admin/partners/${partnerAId}/documents`).expect(403);
  });

  it('admin deletes: row, object and audit; then 404', async () => {
    const [doc] = (await as(partnerA).get('/partner/documents').expect(200)).body as { id: string }[];
    await as(admin).delete(`/admin/partners/${partnerAId}/documents/${doc!.id}`).expect(204);
    expect(storage.objects.size).toBe(0);
    expect(await prisma.auditLog.count({ where: { entityId: partnerAId, action: 'document.delete' } })).toBe(1);
    await as(partnerA).get(`/partner/documents/${doc!.id}`).expect(404);
    await as(admin).delete(`/admin/partners/${partnerAId}/documents/${doc!.id}`).expect(404);
  });
});
