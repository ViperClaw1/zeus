import { IsUUID } from 'class-validator';

// Mirrors StartSessionRequest in openapi.yaml.
export class StartSessionDto {
  @IsUUID() connectorId!: string;
}
