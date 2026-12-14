import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

const _shadow = [
  BoxShadow(color: Color(0x1F000000), offset: Offset(0, 4), blurRadius: 14),
];

/// White 48 px search field over the map. Not in Figma — UI kit style
/// (docs/design.md, open question 5). The clear button shows with text.
class ZeusSearchField extends StatelessWidget {
  const ZeusSearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      boxShadow: _shadow,
    ),
    child: ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: ZeusTextStyles.body.copyWith(
            color: ZeusColors.textSecondary,
          ),
          border: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: ZeusColors.textSecondary,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  color: ZeusColors.textSecondary,
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    ),
  );
}

/// Filter chip: white, dark when [selected]. 32 px, radius 12.
class ZeusChip extends StatelessWidget {
  const ZeusChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: _shadow,
      ),
      child: Material(
        color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              label,
              style: ZeusTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: selected
                    ? ZeusColors.surfaceCard
                    : ZeusColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
