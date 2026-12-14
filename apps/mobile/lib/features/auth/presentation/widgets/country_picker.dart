import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Supported numbers (contract `Phone`): code, digits after it, flag.
enum PhoneCountry {
  kz('+7', 10, _kzFlag),
  kg('+996', 9, _kgFlag);

  const PhoneCountry(this.code, this.digits, this.flagSvg);

  final String code;
  final int digits;
  final String flagSvg;
}

/// Simplified flags (the details are invisible at 32 px).
const _kzFlag = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 10">
<rect width="20" height="10" fill="#00AFCA"/>
<circle cx="10" cy="4.4" r="2.4" fill="none" stroke="#FEC50C" stroke-width=".7" stroke-dasharray=".35 .3"/>
<circle cx="10" cy="4.4" r="1.6" fill="#FEC50C"/>
<path d="M7 7Q10 5.7 13 7Q10 6.5 7 7Z" fill="#FEC50C"/>
<rect x="1" y=".6" width=".5" height="8.8" fill="#FEC50C"/>
</svg>''';

const _kgFlag = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 12">
<rect width="20" height="12" fill="#E8112D"/>
<circle cx="10" cy="6" r="3.4" fill="none" stroke="#FFEF00" stroke-width="1.2" stroke-dasharray=".5 .35"/>
<circle cx="10" cy="6" r="2.3" fill="#FFEF00"/>
<circle cx="10" cy="6" r="1.6" fill="#E8112D"/>
<path d="M8.6 5.2h2.8M8.5 6h3M8.6 6.8h2.8M9.4 4.5v3M10.6 4.5v3" stroke="#FFEF00" stroke-width=".3"/>
</svg>''';

class CountryFlag extends StatelessWidget {
  const CountryFlag(this.country, {super.key});

  final PhoneCountry country;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: SvgPicture.string(
      country.flagSvg,
      width: 32,
      height: 20,
      fit: BoxFit.cover,
    ),
  );
}

/// Country code mode of the phone field: a centred list, tap picks.
class CountryPicker extends StatelessWidget {
  const CountryPicker({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PhoneCountry selected;
  final ValueChanged<PhoneCountry> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final c in PhoneCountry.values)
        InkWell(
          key: Key('country-${c.name}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelected(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountryFlag(c),
                const SizedBox(width: 14),
                SizedBox(
                  width: 72,
                  child: Text(
                    c.code,
                    style: ZeusTextStyles.heading1.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: c == selected
                          ? ZeusColors.actionLink
                          : ZeusColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
