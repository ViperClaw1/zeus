import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zeus_mobile/features/stations/domain/station_qr.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/scanner_parts.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

typedef CameraBuilder =
    Widget Function(
      MobileScannerController controller,
      ValueChanged<String> onCode,
      Widget frame,
    );

/// QR scanner (Figma «Сканирование QR-кода», 217:5539). A station QR goes
/// on to `QrStartScreen`: the limit screen, or the card if a connector has to
/// be picked (spec charging-session «Формат QR»); anything else — «Это не QR-код станции ZEUS». [camera] is replaced
/// in widget tests: the scanner needs native code.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({this.camera = liveCamera, super.key});

  final CameraBuilder camera;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

/// Recognition runs on the device (data residency: nothing leaves it).
/// The scanner hides [frame] on an error: only the message stays.
Widget liveCamera(
  MobileScannerController controller,
  ValueChanged<String> onCode,
  Widget frame,
) => MobileScanner(
  controller: controller,
  overlayBuilder: (_, _) => frame,
  onDetect: (capture) {
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw != null) onCode(raw);
  },
  errorBuilder: (context, error) => CameraError(
    denied: error.errorCode == MobileScannerErrorCode.permissionDenied,
  ),
);

class _QrScannerScreenState extends State<QrScannerScreen> {
  // noDuplicates: the same code held in the frame is reported once.
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  var _done = false;

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onCode(String raw) {
    if (_done) return;
    final qr = parseStationQr(raw);
    if (qr == null) {
      _say(AppLocalizations.of(context).qrNotZeus);
      return;
    }
    _done = true;
    final c = qr.connector;
    // Replace: back from the limit screen or the card goes home, not to the
    // camera.
    context.pushReplacement(
      '/client/qr/${qr.stationId}${c == null ? '' : '?c=$c'}',
    );
  }

  Future<void> _fromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    final capture = await _controller.analyzeImage(
      file.path,
      formats: const [BarcodeFormat.qrCode],
    );
    final raw = capture?.barcodes.firstOrNull?.rawValue;
    if (!mounted) return;
    raw == null ? _say(AppLocalizations.of(context).qrNotFound) : _onCode(raw);
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } on Object {
      // No camera (denied, no torch): the camera box already says so.
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary);
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: CardBackButton(),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.scanTitle,
                style: ZeusTextStyles.heading2.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 8),
              Text(l10n.scanHint, style: muted),
              const SizedBox(height: 16),
              Expanded(
                child: _CameraBox(
                  camera: widget.camera(
                    _controller,
                    _onCode,
                    ScanFrame(hint: l10n.scanFrameHint),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScannerAction(
                    icon: ZeusIcons.torch,
                    label: l10n.torch,
                    onTap: _toggleTorch,
                  ),
                  const SizedBox(width: 56),
                  ScannerAction(
                    icon: ZeusIcons.gallery,
                    label: l10n.gallery,
                    onTap: _fromGallery,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Text(
                  l10n.scanTrouble,
                  textAlign: TextAlign.center,
                  style: muted.copyWith(height: 17 / 14),
                ),
              ),
              const SizedBox(height: 10),
              ZeusButton(label: l10n.done, onPressed: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark rounded box under the camera (gradient shows while it starts).
class _CameraBox extends StatelessWidget {
  const _CameraBox({required this.camera});

  final Widget camera;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.65, -1),
          end: Alignment(0.65, 1),
          colors: [Color(0xFF2B3438), Color(0xFF101416)],
          stops: [0.143, 0.857],
        ),
      ),
      child: SizedBox.expand(child: camera),
    ),
  );
}
