// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'command_outcome.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommandOutcomeCWProxy {
  CommandOutcome status(CommandOutcomeStatusEnum status);

  CommandOutcome reason(String? reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommandOutcome(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommandOutcome(...).copyWith(id: 12, name: "My name")
  /// ````
  CommandOutcome call({CommandOutcomeStatusEnum status, String? reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommandOutcome.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommandOutcome.copyWith.fieldName(...)`
class _$CommandOutcomeCWProxyImpl implements _$CommandOutcomeCWProxy {
  const _$CommandOutcomeCWProxyImpl(this._value);

  final CommandOutcome _value;

  @override
  CommandOutcome status(CommandOutcomeStatusEnum status) =>
      this(status: status);

  @override
  CommandOutcome reason(String? reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommandOutcome(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommandOutcome(...).copyWith(id: 12, name: "My name")
  /// ````
  CommandOutcome call({
    Object? status = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return CommandOutcome(
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CommandOutcomeStatusEnum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
    );
  }
}

extension $CommandOutcomeCopyWith on CommandOutcome {
  /// Returns a callable class that can be used as follows: `instanceOfCommandOutcome.copyWith(...)` or like so:`instanceOfCommandOutcome.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommandOutcomeCWProxy get copyWith => _$CommandOutcomeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommandOutcome _$CommandOutcomeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CommandOutcome', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['status']);
      final val = CommandOutcome(
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$CommandOutcomeStatusEnumEnumMap, v),
        ),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CommandOutcomeToJson(CommandOutcome instance) =>
    <String, dynamic>{
      'status': _$CommandOutcomeStatusEnumEnumMap[instance.status]!,
      'reason': ?instance.reason,
    };

const _$CommandOutcomeStatusEnumEnumMap = {
  CommandOutcomeStatusEnum.accepted: 'accepted',
  CommandOutcomeStatusEnum.rejected: 'rejected',
  CommandOutcomeStatusEnum.failed: 'failed',
};
