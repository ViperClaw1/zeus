import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video.dart';

Widget videoView({
  required String url,
  required Future<String> Function() token,
  required VideoOverlay overlay,
}) => _WhepVideo(url: url, token: token, overlay: overlay);

class _WhepVideo extends StatefulWidget {
  const _WhepVideo({
    required this.url,
    required this.token,
    required this.overlay,
  });

  final String url;
  final Future<String> Function() token;
  final VideoOverlay overlay;

  @override
  State<_WhepVideo> createState() => _WhepVideoState();
}

/// WHEP: a receive-only offer with all ICE candidates, the gateway's answer.
/// 404 — the camera has no source or signal (spec cameras).
class _WhepVideoState extends State<_WhepVideo> {
  web.HTMLVideoElement? _video;
  web.RTCPeerConnection? _pc;
  String? _session;
  VideoState _state = VideoState.connecting;

  /// Bumped on every connect: an older attempt drops its result.
  int _attempt = 0;

  void _set(int attempt, VideoState state) {
    if (!mounted || attempt != _attempt) return;
    // A dropped stream would freeze its last frame under «Нет сигнала».
    if (state != VideoState.playing) _video?.srcObject = null;
    setState(() => _state = state);
  }

  Future<void> _connect() async {
    final attempt = ++_attempt;
    _close();
    _set(attempt, VideoState.connecting);
    final video = _video;
    if (video == null) return;
    final pc = _pc = web.RTCPeerConnection();
    try {
      pc
        ..addTransceiver(
          'video'.toJS,
          web.RTCRtpTransceiverInit(direction: 'recvonly'),
        )
        ..ontrack = (web.RTCTrackEvent e) {
          video.srcObject = e.streams.toDart.first;
          _set(attempt, VideoState.playing);
        }.toJS
        ..onconnectionstatechange = (web.Event _) {
          if (pc.connectionState case 'failed' || 'disconnected') {
            _set(attempt, VideoState.noSignal);
          }
        }.toJS;
      // No argument: the browser makes the offer itself.
      await pc.setLocalDescription().toDart;
      await _gathered(pc);
      final headers = web.Headers()
        ..append('Content-Type', 'application/sdp')
        ..append('Authorization', 'Bearer ${await widget.token()}');
      final res = await web.window
          .fetch(
            widget.url.toJS,
            web.RequestInit(
              method: 'POST',
              headers: headers,
              body: pc.localDescription!.sdp.toJS,
            ),
          )
          .toDart;
      if (res.status == 404) return _set(attempt, VideoState.noSignal);
      if (!res.ok) return _set(attempt, VideoState.failed);
      _session = res.headers.get('Location');
      final answer = (await res.text().toDart).toDart;
      await pc
          .setRemoteDescription(
            web.RTCSessionDescriptionInit(type: 'answer', sdp: answer),
          )
          .toDart;
    } on Object {
      _set(attempt, VideoState.failed);
    }
  }

  /// All candidates go in the offer; at most 3 s (no STUN in a closed net).
  static Future<void> _gathered(web.RTCPeerConnection pc) {
    final done = Completer<void>();
    pc.onicegatheringstatechange = (web.Event _) {
      if (pc.iceGatheringState == 'complete' && !done.isCompleted) {
        done.complete();
      }
    }.toJS;
    if (pc.iceGatheringState == 'complete') return Future.value();
    return done.future.timeout(const Duration(seconds: 3), onTimeout: () {});
  }

  /// The gateway keeps a session until told or timed out: tell it.
  void _close() {
    _pc?.close();
    _pc = null;
    if (_session case final s?) {
      final at = Uri.parse(widget.url).resolve(s).toString();
      unawaited(
        web.window.fetch(at.toJS, web.RequestInit(method: 'DELETE')).toDart,
      );
      _session = null;
    }
  }

  @override
  void dispose() {
    _attempt++;
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      HtmlElementView.fromTagName(
        tagName: 'video',
        onElementCreated: (element) {
          _video = (element as web.HTMLVideoElement)
            ..autoplay = true
            ..muted = true
            ..setAttribute('playsinline', '')
            ..style.width = '100%'
            ..style.height = '100%'
            ..style.objectFit = 'cover';
          unawaited(_connect());
        },
      ),
      widget.overlay(_state, _connect),
    ],
  );
}
