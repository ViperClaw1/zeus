// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rate_support_ticket_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RateSupportTicketRequestCWProxy {
  RateSupportTicketRequest rating(int rating);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RateSupportTicketRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RateSupportTicketRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RateSupportTicketRequest call({int rating});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRateSupportTicketRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRateSupportTicketRequest.copyWith.fieldName(...)`
class _$RateSupportTicketRequestCWProxyImpl
    implements _$RateSupportTicketRequestCWProxy {
  const _$RateSupportTicketRequestCWProxyImpl(this._value);

  final RateSupportTicketRequest _value;

  @override
  RateSupportTicketRequest rating(int rating) => this(rating: rating);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RateSupportTicketRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RateSupportTicketRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RateSupportTicketRequest call({
    Object? rating = const $CopyWithPlaceholder(),
  }) {
    return RateSupportTicketRequest(
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as int,
    );
  }
}

extension $RateSupportTicketRequestCopyWith on RateSupportTicketRequest {
  /// Returns a callable class that can be used as follows: `instanceOfRateSupportTicketRequest.copyWith(...)` or like so:`instanceOfRateSupportTicketRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RateSupportTicketRequestCWProxy get copyWith =>
      _$RateSupportTicketRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RateSupportTicketRequest _$RateSupportTicketRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RateSupportTicketRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['rating']);
  final val = RateSupportTicketRequest(
    rating: $checkedConvert('rating', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$RateSupportTicketRequestToJson(
  RateSupportTicketRequest instance,
) => <String, dynamic>{'rating': instance.rating};
