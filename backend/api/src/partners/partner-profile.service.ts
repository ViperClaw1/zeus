import { HttpStatus, Injectable } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import type { PartnerProfileInputDto } from './dto/partner-profile-input.dto';
import { PartnerProfileRepository, type PartnerRow } from './partner-profile.repository';

/** OpenAPI `PartnerProfile`. */
export interface PartnerProfile {
  name: string | null;
  phone: string;
  taxId: string | null;
  contactName: string | null;
  email: string | null;
  bankName: string | null;
  bankAccount: string | null;
  contractNumber: string | null;
  contractFrom: string | null;
  contractTo: string | null;
  stationsTotal: number;
  ratesBp: number[];
}

const date = (d: Date | null) => (d ? d.toISOString().slice(0, 10) : null);

/** Spec partner-mode «Профиль»: the admin enters company, payout account and contract; the partner reads them. */
@Injectable()
export class PartnerProfileService {
  constructor(private readonly repo: PartnerProfileRepository) {}

  /** The partner's own profile (id from the JWT); the account shows only its last 4 characters. */
  async forPartner(partnerId: string): Promise<PartnerProfile> {
    const view = await this.view(await this.partner(partnerId));
    return { ...view, bankAccount: view.bankAccount && `•••• ${view.bankAccount.slice(-4)}` };
  }

  async forAdmin(partnerId: string): Promise<PartnerProfile> {
    return this.view(await this.partner(partnerId));
  }

  async update(actorId: string, partnerId: string, input: PartnerProfileInputDto): Promise<PartnerProfile> {
    const partner = await this.partner(partnerId);
    const contractTo = input.contractTo ?? null;
    if (contractTo !== null && contractTo < input.contractFrom) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    }
    await this.repo.save(partner, actorId, input.name, {
      taxId: input.taxId,
      contactName: input.contactName ?? null,
      email: input.email ?? null,
      bankName: input.bankName,
      bankAccount: input.bankAccount,
      contractNumber: input.contractNumber,
      contractFrom: new Date(input.contractFrom),
      contractTo: contractTo === null ? null : new Date(contractTo),
    });
    return this.forAdmin(partnerId);
  }

  private async partner(id: string): Promise<PartnerRow> {
    const row = await this.repo.partner(id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return row;
  }

  private async view(u: PartnerRow): Promise<PartnerProfile> {
    const p = u.profile ?? EMPTY;
    const stations = await this.repo.stations(u.id);
    return {
      name: u.name,
      phone: u.phone,
      taxId: p.taxId,
      contactName: p.contactName,
      email: p.email,
      bankName: p.bankName,
      bankAccount: p.bankAccount,
      contractNumber: p.contractNumber,
      contractFrom: date(p.contractFrom),
      contractTo: date(p.contractTo),
      stationsTotal: stations.total,
      ratesBp: stations.ratesBp,
    };
  }
}

/** Not filled in yet: every field null. */
const EMPTY = {
  taxId: null,
  contactName: null,
  email: null,
  bankName: null,
  bankAccount: null,
  contractNumber: null,
  contractFrom: null,
  contractTo: null,
};
