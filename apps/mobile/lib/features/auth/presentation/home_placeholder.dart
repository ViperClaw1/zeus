import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Temporary ClientShell / PartnerShell: proves routing by role and logout.
/// Replaced by the map (Н2) and the partner home (Н8).
class HomePlaceholder extends ConsumerWidget {
  const HomePlaceholder({
    required this.text,
    required this.logoutLabel,
    super.key,
  });

  final String text;
  final String logoutLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Text(text, style: ZeusTextStyles.heading3),
                ),
              ),
              ZeusButton(
                label: logoutLabel,
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
