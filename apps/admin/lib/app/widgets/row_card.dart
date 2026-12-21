import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// A table row on a narrow window (admin-panel.md, «Адаптив»): [title] and
/// [badge] on top, the columns as «label — value» [lines], [actions] below.
class RowCard extends StatelessWidget {
  const RowCard({
    required this.title,
    required this.lines,
    this.badge,
    this.actions = const [],
    this.onTap,
    this.dimmed = false,
    super.key,
  });

  final Widget title;
  final Widget? badge;
  final List<(String, Widget)> lines;
  final List<Widget> actions;
  final VoidCallback? onTap;

  /// A disabled station: the data fades, the actions don't.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final label = ZeusTextStyles.caption.copyWith(
      color: ZeusColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: ZeusColors.surfaceCard,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: ZeusColors.borderDefault),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Opacity(
                  opacity: dimmed ? 0.5 : 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(child: title),
                          ?badge,
                        ],
                      ),
                      for (final (name, value) in lines)
                        Row(
                          spacing: 12,
                          children: [
                            Expanded(child: Text(name, style: label)),
                            Flexible(
                              flex: 2,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: value,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (actions.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: actions,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
