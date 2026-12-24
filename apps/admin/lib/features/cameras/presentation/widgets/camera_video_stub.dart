import 'package:flutter/widgets.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video.dart';

Widget videoView({
  required String url,
  required Future<String> Function() token,
  required VideoOverlay overlay,
}) => overlay(VideoState.connecting, () {});
