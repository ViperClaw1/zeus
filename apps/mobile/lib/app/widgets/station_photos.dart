import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Photos 188 px, radius 24; swipe with dots when there are several, a grey
/// box with a bolt when there are none.
class StationPhotos extends StatefulWidget {
  const StationPhotos({required this.urls, super.key});

  final List<String> urls;

  @override
  State<StationPhotos> createState() => _StationPhotosState();
}

class _StationPhotosState extends State<StationPhotos> {
  var _page = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 188,
        color: ZeusColors.borderDefault,
        child: urls.isEmpty
            ? const Center(child: ZeusIcon(ZeusIcons.bolt, size: 48))
            : Stack(
                children: [
                  PageView(
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final url in urls)
                        Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                  if (urls.length > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: Center(
                        child: ZeusPageDots(count: urls.length, index: _page),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
