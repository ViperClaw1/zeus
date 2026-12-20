import { HeadBucketCommand, PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import { S3PhotoStorage } from './photo-storage';

describe('S3PhotoStorage', () => {
  afterEach(() => jest.restoreAllMocks());

  it('checks the bucket again after a failed first upload, then only once', async () => {
    let up = false;
    const send = jest
      .spyOn(S3Client.prototype, 'send')
      .mockImplementation(() => (up ? Promise.resolve({}) : Promise.reject(new Error('ECONNREFUSED'))));
    const storage = new S3PhotoStorage({
      endpoint: 'http://minio:9000',
      region: 'us-east-1',
      accessKey: 'k',
      secretKey: 's',
      bucket: 'zeus-media',
      publicUrl: 'https://example.kz/media',
    });
    const put = () => storage.put('stations/1/a.jpg', Buffer.from('x'), 'image/jpeg');

    await expect(put()).rejects.toThrow('ECONNREFUSED');
    up = true;
    send.mockClear();
    await expect(put()).resolves.toBe('https://example.kz/media/stations/1/a.jpg');
    await put();

    const sent = send.mock.calls.map(([command]) => command);
    expect(sent.filter((c) => c instanceof HeadBucketCommand)).toHaveLength(1);
    expect(sent.filter((c) => c instanceof PutObjectCommand)).toHaveLength(2);
  });
});
