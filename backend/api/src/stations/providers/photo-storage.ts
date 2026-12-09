import {
  CreateBucketCommand,
  DeleteObjectCommand,
  HeadBucketCommand,
  PutBucketPolicyCommand,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { HttpStatus } from '@nestjs/common';
import { ProblemException } from '../../common/problem';
import type { S3Env } from '../../config/env';

export const PHOTO_STORAGE = Symbol('PHOTO_STORAGE');

/** Public objects for station photos (ADR-0008: MinIO, S3 API). */
export interface PhotoStorage {
  /** Returns the public URL. */
  put(key: string, body: Buffer, contentType: string): Promise<string>;
  delete(key: string): Promise<void>;
  /** Object key of a URL this storage returned; undefined for foreign URLs. */
  keyOf(url: string): string | undefined;
}

export class S3PhotoStorage implements PhotoStorage {
  private readonly s3: S3Client;
  private ready: Promise<void> | undefined;

  constructor(private readonly env: S3Env) {
    this.s3 = new S3Client({
      endpoint: env.endpoint,
      region: env.region,
      forcePathStyle: true, // MinIO
      credentials: { accessKeyId: env.accessKey, secretAccessKey: env.secretKey },
    });
  }

  async put(key: string, body: Buffer, contentType: string): Promise<string> {
    await (this.ready ??= this.ensureBucket());
    await this.s3.send(
      new PutObjectCommand({ Bucket: this.env.bucket, Key: key, Body: body, ContentType: contentType }),
    );
    return `${this.env.publicUrl}/${key}`;
  }

  async delete(key: string): Promise<void> {
    await this.s3.send(new DeleteObjectCommand({ Bucket: this.env.bucket, Key: key }));
  }

  keyOf(url: string): string | undefined {
    const prefix = `${this.env.publicUrl}/`;
    return url.startsWith(prefix) ? url.slice(prefix.length) : undefined;
  }

  /** First upload creates the bucket; photos are public (shown in the app without auth). */
  private async ensureBucket(): Promise<void> {
    const Bucket = this.env.bucket;
    try {
      await this.s3.send(new HeadBucketCommand({ Bucket }));
      return;
    } catch {
      await this.s3.send(new CreateBucketCommand({ Bucket }));
    }
    const Policy = JSON.stringify({
      Version: '2012-10-17',
      Statement: [
        { Effect: 'Allow', Principal: '*', Action: ['s3:GetObject'], Resource: [`arn:aws:s3:::${Bucket}/stations/*`] },
      ],
    });
    await this.s3.send(new PutBucketPolicyCommand({ Bucket, Policy }));
  }
}

/** No S3 configured (dev without MinIO): uploads fail clearly, the rest of the API works. */
export class DisabledPhotoStorage implements PhotoStorage {
  put(): Promise<string> {
    return Promise.reject(new ProblemException(HttpStatus.SERVICE_UNAVAILABLE, 'storage_unavailable'));
  }
  delete(): Promise<void> {
    return Promise.resolve();
  }
  keyOf(): undefined {
    return undefined;
  }
}

/** Tests: objects in memory under `fake://`. */
export class FakePhotoStorage implements PhotoStorage {
  readonly objects = new Map<string, Buffer>();
  put(key: string, body: Buffer): Promise<string> {
    this.objects.set(key, body);
    return Promise.resolve(`fake://${key}`);
  }
  delete(key: string): Promise<void> {
    this.objects.delete(key);
    return Promise.resolve();
  }
  keyOf(url: string): string | undefined {
    return url.startsWith('fake://') ? url.slice('fake://'.length) : undefined;
  }
}
