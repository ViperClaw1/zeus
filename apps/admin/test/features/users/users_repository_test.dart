import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_api/zeus_api.dart' show ZeusApi;
import 'package:zeus_core/zeus_core.dart';

void main() {
  late RequestOptions sent;

  UsersRepository repository(int status, Object? body) {
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent = o;
            final res = Response<Object?>(
              requestOptions: o,
              statusCode: status,
              data: body,
            );
            if (status < 400) return h.resolve(res);
            h.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: o,
                response: res,
              ),
            );
          },
        ),
      );
    return UsersRepository(
      ZeusApi(dio: dio, interceptors: const []).getAdminApi(),
    );
  }

  test('list: filter in the query, a row and the totals', () async {
    final page =
        await repository(200, {
          'items': [
            {
              'id': 'u1',
              'phone': '+77001234567',
              'name': null,
              'role': 'accountant',
              'balance': 0,
              'sessions': 0,
              'createdAt': '2026-12-18T20:00:00Z',
              'blocked': true,
              'charging': false,
            },
          ],
          'total': 21,
          'counts': {'client': 4, 'partner': 2, 'admin': 1, 'accountant': 1},
          'clientBalances': 1000,
        }).list(
          offset: 20,
          limit: 20,
          role: Role.accountant,
          q: '700',
        );
    expect(sent.uri.queryParameters, {
      'role': 'accountant',
      'q': '700',
      'offset': '20',
      'limit': '20',
    });
    expect((page.total, page.accounts, page.averageBalance), (21, 8, 250));
    final u = page.items.single;
    expect((u.role, u.blocked), (Role.accountant, true));
    expect(u.title, '+7 700 123 45 67');
    // 01:00 of the next day in Almaty.
    expect(u.createdAt.day, 19);
  });

  test(
    'refund: the key in the header, the body; refunded in the history',
    () async {
      await repository(201, {
        'id': 'r1',
        'sessionId': 's1',
        'amount': 50050,
        'refunded': 50050,
        'createdAt': '2026-12-24T10:00:00Z',
      }).refund('s1', amount: 50050, reason: 'Недодала', key: 'k1');
      expect(sent.path, '/admin/refunds');
      expect(sent.headers['Idempotency-Key'], 'k1');
      expect(jsonDecode(sent.data as String), {
        'sessionId': 's1',
        'amount': 50050,
        'reason': 'Недодала',
      });

      final page = await repository(200, {
        'items': [
          {
            'id': 's1',
            'status': 'completed',
            'stationId': 'st',
            'connectorId': 'c',
            'startedAt': '2026-12-24T10:00:00Z',
            'cost': 150000,
            'refunded': 50050,
          },
        ],
        'nextCursor': null,
      }).charges('u1');
      expect(page.items.single.refunded, 50050);
      expect(page.items.single.refundable, 150000 - 50050);
      await expectLater(
        repository(409, {
          'code': 'refund_exceeds_cost',
        }).refund('s1', amount: 1, reason: 'r', key: 'k2'),
        throwsA(isA<RefundExceedsCostFailure>()),
      );
    },
  );

  test('refusals of the server become failures', () async {
    for (final (code, matcher) in [
      ('user_exists', isA<UserExistsFailure>()),
      ('balance_not_zero', isA<BalanceNotZeroFailure>()),
      ('partner_has_history', isA<PartnerHasHistoryFailure>()),
      ('cannot_change_self', isA<CannotChangeSelfFailure>()),
    ]) {
      await expectLater(
        repository(409, {'code': code}).delete('u1'),
        throwsA(matcher),
      );
    }
  });
}
