import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus, Logger } from '@nestjs/common';
import type { Response } from 'express';

/** Domain error with a stable `code` (docs/specs/*.md tables). */
export class ProblemException extends HttpException {
  constructor(
    status: HttpStatus,
    readonly code: string,
    readonly retryAfterSec?: number,
  ) {
    super(code, status);
  }
}

/** Every error leaves as RFC 9457 `application/problem+json` with a `code`. */
@Catch()
export class ProblemFilter implements ExceptionFilter {
  private readonly logger = new Logger(ProblemFilter.name);

  catch(error: unknown, host: ArgumentsHost): void {
    const res = host.switchToHttp().getResponse<Response>();
    const status = error instanceof HttpException ? error.getStatus() : 500;
    if (status >= 500) this.logger.error(error);

    if (error instanceof ProblemException && error.retryAfterSec) {
      res.setHeader('Retry-After', String(error.retryAfterSec));
    }
    res
      .status(status)
      .type('application/problem+json')
      .json({
        type: 'about:blank',
        title: HttpStatus[status] ?? 'Error',
        status,
        code: codeOf(error, status),
        ...(status === 400 && error instanceof HttpException ? { detail: detailOf(error) } : {}),
      });
  }
}

function codeOf(error: unknown, status: number): string {
  if (error instanceof ProblemException) return error.code;
  return (
    {
      400: 'validation_failed',
      401: 'unauthorized',
      403: 'forbidden',
      404: 'not_found',
      413: 'payload_too_large',
      429: 'rate_limited',
    }[status] ?? 'internal'
  );
}

/** class-validator messages: field names only, never values (phones are PII). */
function detailOf(error: HttpException): string {
  const body = error.getResponse();
  const message = typeof body === 'object' && body && 'message' in body ? body.message : body;
  return Array.isArray(message) ? message.join('; ') : String(message);
}
