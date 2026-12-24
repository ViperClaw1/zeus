import 'package:zeus_admin/features/cameras/data/cameras_repository.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_core/zeus_core.dart';

/// [cameras] for `list`, [failure] fails it; [lists] counts the calls.
class FakeCameras implements CamerasRepository {
  FakeCameras([this.cameras = const []]);

  List<AdminCamera> cameras;
  AppFailure? failure;
  int lists = 0;

  @override
  Future<List<AdminCamera>> list() async {
    lists++;
    if (failure case final f?) throw f;
    return cameras;
  }

  @override
  Future<String> token(String cameraId) async => 'token-$cameraId';
}
