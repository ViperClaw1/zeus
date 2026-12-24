import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/cameras/data/cameras_repository.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';

final AutoDisposeFutureProvider<List<AdminCamera>> camerasProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(camerasRepositoryProvider).list(),
    );

/// Kept while the admin goes to a camera and back.
final StateProvider<CameraLayout> cameraLayoutProvider = StateProvider(
  (ref) => CameraLayout.threeByTwo,
);

/// Null — all stations.
final StateProvider<String?> cameraStationProvider = StateProvider(
  (ref) => null,
);

/// Bumped by «Перезагрузить камеры»: every player connects anew.
final StateProvider<int> cameraRestartProvider = StateProvider((ref) => 0);
