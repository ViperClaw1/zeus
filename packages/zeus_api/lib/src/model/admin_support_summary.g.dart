// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_support_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSupportSummaryCWProxy {
  AdminSupportSummary open(int open);

  AdminSupportSummary closed(int closed);

  AdminSupportSummary rating(num? rating);

  AdminSupportSummary rated(int rated);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportSummary call({int open, int closed, num? rating, int rated});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminSupportSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminSupportSummary.copyWith.fieldName(...)`
class _$AdminSupportSummaryCWProxyImpl implements _$AdminSupportSummaryCWProxy {
  const _$AdminSupportSummaryCWProxyImpl(this._value);

  final AdminSupportSummary _value;

  @override
  AdminSupportSummary open(int open) => this(open: open);

  @override
  AdminSupportSummary closed(int closed) => this(closed: closed);

  @override
  AdminSupportSummary rating(num? rating) => this(rating: rating);

  @override
  AdminSupportSummary rated(int rated) => this(rated: rated);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportSummary call({
    Object? open = const $CopyWithPlaceholder(),
    Object? closed = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? rated = const $CopyWithPlaceholder(),
  }) {
    return AdminSupportSummary(
      open: open == const $CopyWithPlaceholder()
          ? _value.open
          // ignore: cast_nullable_to_non_nullable
          : open as int,
      closed: closed == const $CopyWithPlaceholder()
          ? _value.closed
          // ignore: cast_nullable_to_non_nullable
          : closed as int,
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as num?,
      rated: rated == const $CopyWithPlaceholder()
          ? _value.rated
          // ignore: cast_nullable_to_non_nullable
          : rated as int,
    );
  }
}

extension $AdminSupportSummaryCopyWith on AdminSupportSummary {
  /// Returns a callable class that can be used as follows: `instanceOfAdminSupportSummary.copyWith(...)` or like so:`instanceOfAdminSupportSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSupportSummaryCWProxy get copyWith =>
      _$AdminSupportSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSupportSummary _$AdminSupportSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSupportSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['open', 'closed', 'rating', 'rated'],
      );
      final val = AdminSupportSummary(
        open: $checkedConvert('open', (v) => (v as num).toInt()),
        closed: $checkedConvert('closed', (v) => (v as num).toInt()),
        rating: $checkedConvert('rating', (v) => v as num?),
        rated: $checkedConvert('rated', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AdminSupportSummaryToJson(
  AdminSupportSummary instance,
) => <String, dynamic>{
  'open': instance.open,
  'closed': instance.closed,
  'rating': instance.rating,
  'rated': instance.rated,
};
