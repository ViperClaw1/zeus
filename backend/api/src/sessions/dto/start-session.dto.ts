import { IsObject, IsOptional, IsUUID } from 'class-validator';

// Mirrors StartSessionRequest in openapi.yaml.
export class StartSessionDto {
  @IsUUID() connectorId!: string;
  /** Accepted and ignored: apps from before 2026-12-19 still send it. */
  @IsOptional() @IsObject() limit?: object;
}
