import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// ZEUS icon set (Figma «ZEUS / Иконки», 474:3835). Stroke icons: [ZeusIcon]
/// recolours them with `color`; without it the Figma colour stays.
enum ZeusIcons {
  arrowLeft('arrow_left'),
  arrowRight('arrow_right'),
  barrier('barrier'),
  bolt('bolt'),
  check('check'),
  chevronRight('chevron_right'),
  gallery('gallery'),
  location('location'),
  phone('phone'),
  plug('plug'),
  routing('routing'),
  tariff('tariff'),
  torch('torch'),
  power('power'),
  time('time'),
  cost('cost'),
  plus('plus'),
  scan('scan'),
  scanFrame('scan_frame'),
  user('user'),
  // 28 px charging telemetry (217:5415).
  metricBolt('metric_bolt'),
  metricCar('metric_car'),
  metricWallet('metric_wallet'),
  // Admin Web, vuesax/bold (340:1119): solid, recolour with `color`.
  flash('flash'),
  users('users'),
  userTag('user_tag'),
  people('people'),
  add('add'),
  edit('edit'),
  chart('chart'),
  monitor('monitor'),
  camera('camera'),
  support('support'),
  settings('settings'),
  logout('logout'),
  search('search'),
  arrowDown('arrow_down'),
  refresh('refresh'),
  more('more'),
  trash('trash'),
  shieldTick('shield_tick'),
  arrowCircleRight('arrow_circle_right'),
  batteryCharging('battery_charging'),
  danger('danger'),
  eye('eye'),
  filter('filter'),
  closeCircle('close_circle'),
  calendar('calendar'),
  walletMoney('wallet_money'),
  dollarCircle('dollar_circle'),
  electricity('electricity'),
  receipt('receipt'),
  receipt2('receipt_2'),
  // Profile menu (vuesax/bold).
  settingsBold('settings_bold'),
  clock('clock'),
  infoCircle('info_circle'),
  download('download'),
  // Profile cards (217:6689, 217:6697): «Лист · 28» and «Чат · 25».
  leaf('leaf'),
  chat('chat'),
  // Support chat (219:7686): «Назад (чат)», «Скрепка», «Отправить» · 24.
  chevronLeft('chevron_left'),
  attach('attach'),
  send('send'),
  // Partner cabinet (496:23113), vuesax/bold.
  home('home'),
  moneySend('money_send'),
  documentText('document_text'),
  documentDownload('document_download'),
  // Admin «07 Техподдержка» (347:3560), vuesax/bold.
  messageQuestion('message_question'),
  tickCircle('tick_circle'),
  statusUp('status_up'),
  paperclip('paperclip'),
  send2('send_2'),
  // Admin topbar of a narrow window: opens the sidebar (vuesax/linear).
  menu('menu'),

  // A camera tile → its full screen (vuesax/bold/maximize-4, 346:3166).
  maximize('maximize');

  const ZeusIcons(this._file);

  final String _file;

  String get asset => 'assets/icons/$_file.svg';
}

class ZeusIcon extends StatelessWidget {
  const ZeusIcon(this.icon, {this.size = 20, this.color, super.key});

  final ZeusIcons icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color;
    return SvgPicture.asset(
      icon.asset,
      package: 'zeus_ui',
      width: size,
      height: size,
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}
