import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final camerasRepositoryProvider = Provider<CamerasRepository>(
  (ref) => CamerasRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// `/admin/cameras*`; errors leave as [AppFailure].
class CamerasRepository {
  CamerasRepository(this._api);

  final api.AdminApi _api;

  /// By station number, then by name.
  Future<List<AdminCamera>> list() => _guard(() async {
    final all = (await _api.listCameras()).data!;
    return [
      for (final c in all) (id: c.id, stationId: c.stationId, name: c.name),
    ];
  });

  /// Lives 60 s, only to connect: a started stream outlives it.
  Future<String> token(String cameraId) => _guard(
    () async => (await _api.createStreamToken(cameraId: cameraId)).data!.token,
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}
