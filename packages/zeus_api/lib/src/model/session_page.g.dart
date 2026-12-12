// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SessionPageCWProxy {
  SessionPage items(List<ChargingSession> items);

  SessionPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SessionPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SessionPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SessionPage call({List<ChargingSession> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSessionPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSessionPage.copyWith.fieldName(...)`
class _$SessionPageCWProxyImpl implements _$SessionPageCWProxy {
  const _$SessionPageCWProxyImpl(this._value);

  final SessionPage _value;

  @override
  SessionPage items(List<ChargingSession> items) => this(items: items);

  @override
  SessionPage nextCursor(String? nextCursor) => this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SessionPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SessionPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SessionPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return SessionPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ChargingSession>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $SessionPageCopyWith on SessionPage {
  /// Returns a callable class that can be used as follows: `instanceOfSessionPage.copyWith(...)` or like so:`instanceOfSessionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SessionPageCWProxy get copyWith => _$SessionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionPage _$SessionPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = SessionPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ChargingSession.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SessionPageToJson(SessionPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': ?instance.nextCursor,
    };
