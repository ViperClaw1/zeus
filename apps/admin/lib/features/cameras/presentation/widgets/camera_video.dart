import 'package:flutter/widgets.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video_stub.dart'
    if (dart.library.js_interop) 'package:zeus_admin/features/cameras/presentation/widgets/camera_video_web.dart'
    as platform;

enum VideoState { connecting, playing, noSignal, failed }

/// What to draw over the video in [VideoState]; `retry` connects anew.
typedef VideoOverlay = Widget Function(VideoState state, VoidCallback retry);

const _media = String.fromEnvironment('MEDIA_BASE_URL');

/// WHEP address of a camera. Prod: Caddy on the API's host,
/// `/media/webrtc/<id>/whep` (ADR-0009); dev MediaMTX without Caddy:
/// `--dart-define=MEDIA_BASE_URL=http://localhost:8889`.
String whepUrl(String apiBaseUrl, String cameraId) => _media.isNotEmpty
    ? '$_media/$cameraId/whep'
    : Uri.parse(
        apiBaseUrl,
      ).replace(path: '/media/webrtc/$cameraId/whep').toString();

/// Live video of one camera over WebRTC; the VM (tests) shows only the
/// overlay. A fresh [token] for every connect.
class CameraVideo extends StatelessWidget {
  const CameraVideo({
    required this.url,
    required this.token,
    required this.overlay,
    super.key,
  });

  final String url;
  final Future<String> Function() token;
  final VideoOverlay overlay;

  @override
  Widget build(BuildContext context) =>
      platform.videoView(url: url, token: token, overlay: overlay);
}
