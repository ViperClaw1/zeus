import { randomUUID } from 'node:crypto';
import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import type { PartnerDocument as Row } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { PHOTO_STORAGE, type PhotoStorage } from '../stations/providers/photo-storage';
import { PartnerDocumentsRepository } from './partner-documents.repository';

export const MAX_DOCUMENT_BYTES = 10 * 1024 * 1024;
const PDF_MAGIC = Buffer.from('%PDF-');

/** OpenAPI `PartnerDocument`. */
export interface PartnerDocument {
  id: string;
  title: string;
  sizeBytes: number;
  createdAt: string;
}

const view = (r: Row): PartnerDocument => ({
  id: r.id,
  title: r.title,
  sizeBytes: r.sizeBytes,
  createdAt: r.createdAt.toISOString(),
});

/** Spec partner-mode «Договор и условия»: the admin uploads PDFs, the partner downloads own through the API. */
@Injectable()
export class PartnerDocumentsService {
  private readonly logger = new Logger(PartnerDocumentsService.name);

  constructor(
    private readonly repo: PartnerDocumentsRepository,
    @Inject(PHOTO_STORAGE) private readonly storage: PhotoStorage,
  ) {}

  /** The partner id comes from the JWT (partner route) or is checked to be a partner (admin route). */
  async list(partnerId: string): Promise<PartnerDocument[]> {
    return (await this.repo.list(partnerId)).map(view);
  }

  async listForAdmin(partnerId: string): Promise<PartnerDocument[]> {
    await this.assertPartner(partnerId);
    return this.list(partnerId);
  }

  /** The PDF bytes of the partner's own document; a foreign id is 404 (rule 3). */
  async file(partnerId: string, id: string): Promise<Buffer> {
    const doc = await this.repo.find(partnerId, id);
    const body = doc && (await this.storage.get(doc.objectKey));
    if (!body) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return body;
  }

  async add(
    actorId: string,
    partnerId: string,
    title: string,
    file: { buffer: Buffer; size: number } | undefined,
  ): Promise<PartnerDocument> {
    // By content, not by the client's MIME type: a PDF starts with `%PDF-`.
    if (!file || !file.buffer.subarray(0, PDF_MAGIC.length).equals(PDF_MAGIC)) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'unsupported_document');
    }
    await this.assertPartner(partnerId);
    const objectKey = `partners/${partnerId}/${randomUUID()}.pdf`;
    await this.storage.put(objectKey, file.buffer, 'application/pdf');
    const row = await this.repo
      .add(actorId, { partnerId, title, objectKey, sizeBytes: file.size })
      .catch(async (e: unknown) => {
        await this.storage.delete(objectKey).catch(() => undefined); // no orphan object
        throw e;
      });
    return view(row);
  }

  async remove(actorId: string, partnerId: string, id: string): Promise<void> {
    const doc = await this.repo.find(partnerId, id);
    if (!doc) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    await this.repo.remove(actorId, doc);
    // The row is gone, so the file is unreachable; a stray object only costs storage.
    await this.storage.delete(doc.objectKey).catch((e: unknown) => this.logger.warn(e));
  }

  private async assertPartner(id: string): Promise<void> {
    if (!(await this.repo.isPartner(id))) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
  }
}
