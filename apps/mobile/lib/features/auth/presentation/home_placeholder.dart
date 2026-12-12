import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Temporary screen until its feature lands: the partner home (Н8), the
/// client profile and top-up (Н7). [logoutLabel] adds «Выйти»; the app bar
/// shows «back» when the screen was pushed.
class HomePlaceholder extends ConsumerWidget {
  const HomePlaceholder({required this.text, this.logoutLabel, super.key});

  final String text;
  final String? logoutLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logout = logoutLabel;
    return Scaffold(
      appBar: AppBar(),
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
              if (logout != null)
                ZeusButton(
                  label: logout,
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
