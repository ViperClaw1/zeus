import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/users/data/partners_repository.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_api/zeus_api.dart' show AdminApi, ZeusApi;
import 'package:zeus_core/zeus_core.dart';

void main() {
  late RequestOptions sent;

  AdminApi admin(Object? body) => ZeusApi(
    dio: Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent = o;
            h.resolve(
              Response<Object?>(requestOptions: o, statusCode: 200, data: body),
            );
          },
        ),
      ),
    interceptors: const [],
  ).getAdminApi();

  final empty = {
    'name': null,
    'phone': '+77001234567',
    'taxId': null,
    'contactName': null,
    'email': null,
    'bankName': null,
    'bankAccount': null,
    'contractNumber': null,
    'contractFrom': null,
    'contractTo': null,
    'stationsTotal': 0,
    'ratesBp': <int>[],
  };

  test('profile: nothing filled in; filled in', () async {
    final blank = await PartnersRepository(admin(empty)).profile('p1');
    expect((blank.details, blank.name), (null, null));
    final p = await PartnersRepository(
      admin({
        ...empty,
        'name': 'ТОО',
        'taxId': '123456789012',
        'bankName': 'Kaspi',
        'bankAccount': 'KZ123456',
        'contractNumber': '7',
        'contractFrom': '2026-07-18',
      }),
    ).profile('p1');
    expect(p.details!.contractFrom, DateTime(2026, 7, 18));
    expect(p.details!.contractTo, isNull);
  });

  test('the contract days are sent without the time', () async {
    await PartnersRepository(admin(empty)).saveDetails(
      'p1',
      PartnerDetails(
        company: 'ТОО',
        taxId: '123456789012',
        contactName: null,
        email: null,
        bankName: 'Kaspi',
        bankAccount: 'KZ123456',
        contractNumber: '7',
        contractFrom: DateTime(2026, 7, 18),
        contractTo: null,
      ),
    );
    final body = sent.data! as String;
    expect(body, contains('"contractFrom":"2026-07-18"'));
    expect(body, contains('"contractTo":null'));
  });

  test('a document goes as a form', () async {
    await PartnersRepository(
      admin({
        'id': 'd1',
        'title': 'Договор',
        'sizeBytes': 2,
        'createdAt': '2026-12-20T00:00:00Z',
      }),
    ).addDocument('p1', 'Договор', (
      name: 'a.pdf',
      bytes: Uint8List.fromList([1, 2]),
    ));
    final form = sent.data! as FormData;
    expect(form.fields.single.value, 'Договор');
    expect(form.files.single.value.filename, 'a.pdf');
  });

  test('charges: the cursor, Almaty time, absent numbers, states', () async {
    Map<String, Object?> session(String status) => {
      'id': status,
      'status': status,
      'stationId': 's1',
      'connectorId': 'c1',
      'startedAt': '2026-12-19T20:00:00Z',
    };
    final page = await UsersRepository(
      admin({
        'items': [session('stopping'), session('completed'), session('failed')],
        'nextCursor': 'failed',
      }),
    ).charges('u1', cursor: 'x');
    expect(sent.uri.queryParameters, {'cursor': 'x'});
    expect(page.next, 'failed');
    expect([for (final c in page.items) c.state], ChargeState.values);
    final c = page.items.first;
    expect((c.startedAt.day, c.startedAt.hour), (20, 1));
    expect((c.cost, c.energyWh, c.endedAt), (0, 0, null));
  });

  test('card: totals and the running charge', () async {
    final card = await UsersRepository(
      admin({
        'id': 'u1',
        'phone': '+77001234567',
        'name': 'Азамат',
        'role': 'client',
        'balance': 100,
        'sessions': 2,
        'createdAt': '2026-12-18T20:00:00Z',
        'blocked': false,
        'charging': true,
        'energyWh': 3000,
        'spent': 36000,
        'activeSession': {
          'id': 's',
          'status': 'charging',
          'stationId': 's1',
          'connectorId': 'c1',
          'startedAt': '2026-12-19T20:00:00Z',
          'cost': 5300,
        },
      }),
    ).card('u1');
    expect(
      (card.user.role, card.energyWh, card.spent),
      (
        Role.client,
        3000,
        36000,
      ),
    );
    expect((card.active!.cost, card.active!.state), (5300, ChargeState.active));
  });
}
