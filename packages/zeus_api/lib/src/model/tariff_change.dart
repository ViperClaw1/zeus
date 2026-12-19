//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tariff_change.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TariffChange {
  /// Returns a new [TariffChange] instance.
  TariffChange({

    required  this.stationIds,

    required  this.pricePerKwh,
  });

  @JsonKey(
    
    name: r'stationIds',
    required: true,
    includeIfNull: false,
  )


  final Set<String> stationIds;



      /// Больше нуля
          // minimum: 0
  @JsonKey(
    
    name: r'pricePerKwh',
    required: true,
    includeIfNull: false,
  )


  final int pricePerKwh;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TariffChange &&
      other.stationIds == stationIds &&
      other.pricePerKwh == pricePerKwh;

    @override
    int get hashCode =>
        stationIds.hashCode +
        pricePerKwh.hashCode;

  factory TariffChange.fromJson(Map<String, dynamic> json) => _$TariffChangeFromJson(json);

  Map<String, dynamic> toJson() => _$TariffChangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

