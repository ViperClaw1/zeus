import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Temporary screen until its feature lands: top-up (Н7), the support chat
/// (phase 5). The app bar shows «back».
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: Center(child: Text(text, style: ZeusTextStyles.heading3)),
    ),
  );
}
