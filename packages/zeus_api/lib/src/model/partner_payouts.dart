//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/partner_payouts_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_payouts.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerPayouts {
  /// Returns a new [PartnerPayouts] instance.
  PartnerPayouts({

    required  this.owed,

    required  this.items,
  });

      /// Начислено и ещё не выплачено: баланс partner_payable
          // minimum: 0
  @JsonKey(
    
    name: r'owed',
    required: true,
    includeIfNull: false,
  )


  final int owed;



      /// Новые сверху
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<PartnerPayoutsItemsInner> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerPayouts &&
      other.owed == owed &&
      other.items == items;

    @override
    int get hashCode =>
        owed.hashCode +
        items.hashCode;

  factory PartnerPayouts.fromJson(Map<String, dynamic> json) => _$PartnerPayoutsFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerPayoutsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

