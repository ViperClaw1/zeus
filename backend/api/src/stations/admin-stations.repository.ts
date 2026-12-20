import { Injectable } from '@nestjs/common';
import type { SessionStatus } from '@prisma/client';
import { recordAudit, type AuditEntry } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';
import type { StationInputDto } from './dto/station-input.dto';
import { withConnectors, type StationRow } from './stations.repository';

export interface AdminExtras {
  partnerName: string | null;
  activeSessions: { id: string; connectorId: string; startedAt: string }[];
}

/** Sessions the station is serving now (spec charging-session states). */
const ACTIVE: SessionStatus[] = ['pending', 'authorized', 'charging', 'stopping'];

/** Change + audit row in one transaction; `audit` maps rows to the logged JSON. */
type Audit = { actorId: string; snapshot: (row: StationRow) => unknown };

@Injectable()
export class AdminStationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  find(id: string): Promise<StationRow | null> {
    return this.prisma.station.findUnique({ where: { id }, include: withConnectors });
  }

  /** Admin-only fields per station: partner name, sessions in progress. */
  async extras(ids: string[]): Promise<Map<string, AdminExtras>> {
    const rows = await this.prisma.station.findMany({
      where: { id: { in: ids } },
      select: {
        id: true,
        partner: { select: { name: true, phone: true } },
        sessions: {
          where: { status: { in: ACTIVE } },
          select: { id: true, connectorId: true, startedAt: true },
          orderBy: { startedAt: 'asc' },
        },
      },
    });
    return new Map(
      rows.map((r) => [
        r.id,
        {
          partnerName: r.partner ? (r.partner.name ?? r.partner.phone) : null,
          activeSessions: r.sessions.map((s) => ({ ...s, startedAt: s.startedAt.toISOString() })),
        },
      ]),
    );
  }

  /** An action without a row change (remote commands). */
  audit(e: AuditEntry): Promise<void> {
    return recordAudit(this.prisma, e);
  }

  async isPartner(id: string): Promise<boolean> {
    return (await this.prisma.user.count({ where: { id, role: 'partner' } })) > 0;
  }

  create(input: StationInputDto, audit: Audit): Promise<StationRow> {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.station.create({
        data: { ...fields(input), connectors: { create: input.connectors } },
        include: withConnectors,
      });
      await recordAudit(tx, {
        actorId: audit.actorId,
        action: 'station.create',
        entityId: row.id,
        after: audit.snapshot(row),
      });
      return row;
    });
  }

  /** null when the station does not exist. Connector status is kept: CSMS owns it. */
  update(id: string, input: StationInputDto, audit: Audit): Promise<StationRow | null> {
    return this.prisma.$transaction(async (tx) => {
      const before = await tx.station.findUnique({ where: { id }, include: withConnectors });
      if (!before) return null;
      // Another charge box: the link of the old one says nothing about it.
      const link = before.ocppId === input.ocppId ? {} : { online: false, offlineSince: new Date() };
      await tx.station.update({ where: { id }, data: { ...fields(input), ...link } });
      const ids = input.connectors.map((c) => c.ocppConnectorId);
      await tx.connector.deleteMany({ where: { stationId: id, ocppConnectorId: { notIn: ids } } });
      for (const c of input.connectors) {
        const key = { stationId: id, ocppConnectorId: c.ocppConnectorId };
        const data = { type: c.type, currentType: c.currentType, powerKw: c.powerKw };
        await tx.connector.upsert({
          where: { stationId_ocppConnectorId: key },
          create: { ...key, ...data },
          update: data,
        });
      }
      const after = await tx.station.findUniqueOrThrow({ where: { id }, include: withConnectors });
      await recordAudit(tx, {
        actorId: audit.actorId,
        action: 'station.update',
        entityId: id,
        before: audit.snapshot(before),
        after: audit.snapshot(after),
      });
      return after;
    });
  }

  /** One price for several stations, all or nothing: null when any of them does not exist. */
  setPrice(ids: string[], price: bigint, actorId: string): Promise<StationRow[] | null> {
    return this.prisma.$transaction(async (tx) => {
      // Locked in id order: the logged «before» is what was replaced, and two changes cannot deadlock.
      const before = await tx.$queryRaw<{ id: string; price: bigint }[]>`
        SELECT id, price_per_kwh AS price FROM stations WHERE id = ANY(${ids}::uuid[]) ORDER BY id FOR UPDATE`;
      if (before.length !== ids.length) return null;
      for (const s of before.filter((b) => b.price !== price)) {
        await tx.station.update({ where: { id: s.id }, data: { pricePerKwh: price } });
        await recordAudit(tx, {
          actorId,
          action: 'station.tariff',
          entityId: s.id,
          before: { pricePerKwh: Number(s.price) },
          after: { pricePerKwh: Number(price) },
        });
      }
      return tx.station.findMany({
        where: { id: { in: ids } },
        include: withConnectors,
        orderBy: { number: 'asc' },
      });
    });
  }

  /** Atomic append; null when the station does not exist. */
  addPhoto(id: string, url: string, audit: Audit): Promise<StationRow | null> {
    return this.photos(id, audit, 'station.photo.add', (photos) => [...photos, url]);
  }

  removePhoto(id: string, url: string, audit: Audit): Promise<StationRow | null> {
    return this.photos(id, audit, 'station.photo.remove', (photos) => photos.filter((p) => p !== url));
  }

  private photos(id: string, audit: Audit, action: string, change: (p: string[]) => string[]) {
    return this.prisma.$transaction(async (tx) => {
      // Row lock: concurrent uploads to one station must not lose each other's photo.
      await tx.$queryRaw`SELECT 1 FROM stations WHERE id = ${id}::uuid FOR UPDATE`;
      const before = await tx.station.findUnique({ where: { id }, include: withConnectors });
      if (!before) return null;
      const after = await tx.station.update({
        where: { id },
        data: { photos: change(before.photos) },
        include: withConnectors,
      });
      await recordAudit(tx, {
        actorId: audit.actorId,
        action,
        entityId: id,
        before: { photos: before.photos },
        after: { photos: after.photos },
      });
      return after;
    });
  }
}

function fields(i: StationInputDto) {
  return {
    number: i.stationNo,
    name: i.name,
    address: i.address ?? null,
    lat: i.lat,
    lon: i.lon,
    ocppId: i.ocppId,
    enabled: i.enabled,
    partnerId: i.partnerId ?? null,
    partnerRateBp: i.partnerRateBp ?? null,
    pricePerKwh: BigInt(i.tariff.pricePerKwh),
    idleFeePerMinute: i.tariff.idleFeePerMinute === undefined ? null : BigInt(i.tariff.idleFeePerMinute),
    hasBarrier: i.barrierPhones != null,
    barrierPhones: i.barrierPhones ?? [],
  };
}
