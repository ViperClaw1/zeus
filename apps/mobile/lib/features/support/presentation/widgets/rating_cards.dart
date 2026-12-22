import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_cards.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// One star (30 px): the outline, or the filled one cut from the «5 из 5» row.
class _Star extends StatelessWidget {
  const _Star({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 30,
    child: filled
        ? ClipRect(
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              maxWidth: 234,
              child: SvgPicture.asset(
                'assets/support/stars_filled.svg',
                width: 234,
                height: 30,
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(0.7, 0, 0.7, 2.9),
            child: SvgPicture.asset('assets/support/star.svg'),
          ),
  );
}

/// 09 «Мы помогли решить вопрос?» (218:992): stars, then «Отправить оценку».
class RatingCard extends StatefulWidget {
  const RatingCard({required this.onRate, super.key});

  final Future<void> Function(int rating) onRate;

  @override
  State<RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<RatingCard> {
  int _rating = 0;
  bool _sending = false;

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      await widget.onRate(_rating);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = ZeusTextStyles.micro.copyWith(
      color: ZeusColors.textSecondary,
    );
    return ChatCard(
      center: true,
      child: Column(
        children: [
          Text(
            l10n.supportRateTitle,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.heading3,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.supportRateHint,
            textAlign: TextAlign.center,
            style: chatHint,
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Semantics(
                  button: true,
                  label: '$i',
                  child: GestureDetector(
                    onTap: () => setState(() => _rating = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.5),
                      child: _Star(filled: i <= _rating),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.supportRateBad, style: small),
              Text(l10n.supportRateGood, style: small),
            ],
          ),
          const SizedBox(height: 11),
          ZeusButton(
            label: l10n.supportRateSend,
            loading: _sending,
            onPressed: _rating == 0 ? null : _send,
          ),
        ],
      ),
    );
  }
}

/// 10 «Спасибо за оценку!» (218:1015).
class RatedCard extends StatelessWidget {
  const RatedCard({required this.rating, super.key});

  final int rating;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ChatCard(
      center: true,
      child: Column(
        children: [
          Text(
            l10n.supportRatedTitle,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.heading3,
          ),
          const SizedBox(height: 11),
          Text(
            l10n.supportRatedBody,
            textAlign: TextAlign.center,
            style: chatHint,
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.5),
                  child: _Star(filled: i <= rating),
                ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            l10n.supportRatedValue(rating),
            textAlign: TextAlign.center,
            style: chatHint,
          ),
        ],
      ),
    );
  }
}
