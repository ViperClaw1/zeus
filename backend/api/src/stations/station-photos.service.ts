import { randomUUID } from 'node:crypto';
import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import { AdminStationsRepository } from './admin-stations.repository';
import { AdminStationsService, snapshot, type AdminStation } from './admin-stations.service';
import { PHOTO_STORAGE, type PhotoStorage } from './providers/photo-storage';

export const PHOTO_TYPES = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' } as const;
export const MAX_PHOTO_BYTES = 5 * 1024 * 1024;
const MAX_PHOTOS = 10;

export interface Upload {
  buffer: Buffer;
  mimetype: string;
}

/** Spec admin-panel «фото»: S3 object + URL in `stations.photos` + audit. */
@Injectable()
export class StationPhotosService {
  private readonly logger = new Logger(StationPhotosService.name);

  constructor(
    private readonly repo: AdminStationsRepository,
    private readonly stations: AdminStationsService,
    @Inject(PHOTO_STORAGE) private readonly storage: PhotoStorage,
  ) {}

  async add(actorId: string, stationId: string, file: Upload | undefined): Promise<AdminStation> {
    const ext = file && PHOTO_TYPES[file.mimetype as keyof typeof PHOTO_TYPES];
    if (!file || !ext) throw new ProblemException(HttpStatus.BAD_REQUEST, 'unsupported_photo');
    const station = await this.repo.find(stationId);
    if (!station) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    if (station.photos.length >= MAX_PHOTOS) throw new ProblemException(HttpStatus.BAD_REQUEST, 'too_many_photos');

    const key = `stations/${stationId}/${randomUUID()}.${ext}`;
    const url = await this.storage.put(key, file.buffer, file.mimetype);
    const row = await this.repo.addPhoto(stationId, url, { actorId, snapshot }).catch(async (e: unknown) => {
      await this.storage.delete(key).catch(() => undefined); // no orphan object
      throw e;
    });
    if (!row) {
      await this.storage.delete(key).catch(() => undefined);
      throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    }
    return this.stations.one(row);
  }

  /** `photoId` = last path segment of the photo URL. */
  async remove(actorId: string, stationId: string, photoId: string): Promise<void> {
    const station = await this.repo.find(stationId);
    const url = station?.photos.find((p) => this.storage.keyOf(p) === `stations/${stationId}/${photoId}`);
    if (!url) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    await this.repo.removePhoto(stationId, url, { actorId, snapshot });
    // The URL is already gone from the station; a stray object only costs storage.
    await this.storage.delete(`stations/${stationId}/${photoId}`).catch((e: unknown) => this.logger.warn(e));
  }
}
