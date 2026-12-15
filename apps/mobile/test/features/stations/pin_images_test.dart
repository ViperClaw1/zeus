import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/pin_images.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

import 'fixtures.dart';

void main() {
  final ru = lookupAppLocalizations(const Locale('ru'));

  test('look by zoom: text pill from 16, bolt circle below', () {
    expect(pinLookAt(13), PinLook.compact);
    expect(pinLookAt(15.9), PinLook.compact);
    expect(pinLookAt(16), PinLook.detailed);
    expect(clusterMaxZoom, lessThan(14));
  });

  test('label and colour for each status', () {
    final free = station();
    final busy = station(
      connectors: [connector(status: ConnectorStatus.charging)],
    );
    final offline = station(online: false);
    expect(pinLabel(free, ru), '1/2 • 60 кВт');
    expect(pinLabel(busy, ru), '1/1 • занята');
    expect(pinLabel(offline, ru), 'Недоступна');
    expect(
      [free, busy, offline].map(pinStatus),
      ZeusPinStatus.values,
    );
  });

  test('cluster caption agrees with the number', () {
    expect(ru.stationsCaption(2), 'станции');
    expect(ru.stationsCaption(5), 'станций');
    expect(ru.stationsCaption(21), 'станция');
  });

  testWidgets('renders a pin offscreen to PNG at the device ratio', (
    tester,
  ) async {
    final view = tester.view;
    final p = (await tester.runAsync(
      () => renderPin(
        stationPin(station(), PinLook.detailed, ru),
        view: view,
        pixelRatio: 2,
      ),
    ))!;
    expect(p.png.lengthInBytes, greaterThan(0));
    expect(p.width, (p.logicalWidth * 2).round());
    // The point sits near the bottom, inside the glow padding.
    final y = pinAnchorY(PinLook.detailed, p, 2);
    expect(y, inExclusiveRange(0.5, 1));
    expect(pinAnchorY(PinLook.compact, p, 2), 0.5);
  });
}
