import type { SmsProvider } from './providers/sms.provider';
import { deliver } from './sms.service';

describe('SMS delivery', () => {
  const job = { phone: '+77001110000', text: 'ZEUS: код входа 123456', expiresAt: 1_000 };

  it('sends a live job; a provider error throws so BullMQ retries', async () => {
    const provider = { send: jest.fn().mockResolvedValue(undefined) };
    await expect(deliver(provider as unknown as SmsProvider, job, 999)).resolves.toBe(true);
    expect(provider.send).toHaveBeenCalledWith(job.phone, job.text);

    provider.send.mockRejectedValueOnce(new Error('503'));
    await expect(deliver(provider as unknown as SmsProvider, job, 999)).rejects.toThrow('503');
  });

  it('a job picked up after the code expired sends nothing', async () => {
    const provider = { send: jest.fn() };
    await expect(deliver(provider as unknown as SmsProvider, job, 1_000)).resolves.toBe(false);
    expect(provider.send).not.toHaveBeenCalled();
  });
});
