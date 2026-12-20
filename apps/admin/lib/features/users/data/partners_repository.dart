import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final partnersRepositoryProvider = Provider<PartnersRepository>(
  (ref) => PartnersRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// Requisites and documents of a partner; errors leave as [AppFailure].
class PartnersRepository {
  PartnersRepository(this._api);

  final api.AdminApi _api;

  Future<PartnerProfile> profile(String id) => _guard(() async {
    final p = (await _api.getAdminPartnerProfile(partnerId: id)).data!;
    final account = p.bankAccount;
    return PartnerProfile(
      name: p.name,
      stations: p.stationsTotal,
      ratesBp: p.ratesBp,
      // The server saves them together: an account means they all are there.
      details: account == null
          ? null
          : PartnerDetails(
              company: p.name ?? '',
              taxId: p.taxId!,
              contactName: p.contactName,
              email: p.email,
              bankName: p.bankName!,
              bankAccount: account,
              contractNumber: p.contractNumber!,
              contractFrom: p.contractFrom!,
              contractTo: p.contractTo,
            ),
    );
  });

  Future<void> saveDetails(String id, PartnerDetails d) => _guard(
    () => _api.updatePartnerProfile(
      partnerId: id,
      partnerProfileInput: _ProfileInput(
        name: d.company,
        taxId: d.taxId,
        contactName: d.contactName,
        email: d.email,
        bankName: d.bankName,
        bankAccount: d.bankAccount,
        contractNumber: d.contractNumber,
        contractFrom: d.contractFrom,
        contractTo: d.contractTo,
      ),
    ),
  );

  Future<List<PartnerDocument>> documents(String id) => _guard(
    () async => [
      for (final d in (await _api.listAdminPartnerDocuments(
        partnerId: id,
      )).data!)
        PartnerDocument(
          id: d.id,
          title: d.title,
          sizeBytes: d.sizeBytes,
          createdAt: almatyTime(d.createdAt),
        ),
    ],
  );

  Future<void> addDocument(String id, String title, PickedFile file) => _guard(
    () => _api.addPartnerDocument(
      partnerId: id,
      title: title,
      file: MultipartFile.fromBytes(file.bytes, filename: file.name),
    ),
  );

  Future<void> deleteDocument(String id, String documentId) => _guard(
    () => _api.deletePartnerDocument(partnerId: id, documentId: documentId),
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// The contract's days are `format: date`, but the generated model writes
/// them with the time — 400 `validation_failed`.
class _ProfileInput extends api.PartnerProfileInput {
  _ProfileInput({
    required super.name,
    required super.taxId,
    required super.contactName,
    required super.email,
    required super.bankName,
    required super.bankAccount,
    required super.contractNumber,
    required super.contractFrom,
    required super.contractTo,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'contractFrom': _day(contractFrom),
    'contractTo': switch (contractTo) {
      final day? => _day(day),
      null => null,
    },
  };

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);
}
