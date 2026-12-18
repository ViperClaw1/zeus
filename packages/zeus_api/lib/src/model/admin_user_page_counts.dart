//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_user_page_counts.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUserPageCounts {
  /// Returns a new [AdminUserPageCounts] instance.
  AdminUserPageCounts({

    required  this.client,

    required  this.partner,

    required  this.admin,

    required  this.accountant,
  });

  @JsonKey(
    
    name: r'client',
    required: true,
    includeIfNull: false,
  )


  final int client;



  @JsonKey(
    
    name: r'partner',
    required: true,
    includeIfNull: false,
  )


  final int partner;



  @JsonKey(
    
    name: r'admin',
    required: true,
    includeIfNull: false,
  )


  final int admin;



  @JsonKey(
    
    name: r'accountant',
    required: true,
    includeIfNull: false,
  )


  final int accountant;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUserPageCounts &&
      other.client == client &&
      other.partner == partner &&
      other.admin == admin &&
      other.accountant == accountant;

    @override
    int get hashCode =>
        client.hashCode +
        partner.hashCode +
        admin.hashCode +
        accountant.hashCode;

  factory AdminUserPageCounts.fromJson(Map<String, dynamic> json) => _$AdminUserPageCountsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserPageCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

