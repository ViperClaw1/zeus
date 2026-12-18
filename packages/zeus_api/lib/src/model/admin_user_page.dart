//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/admin_user_page_counts.dart';
import 'package:zeus_api/src/model/admin_user.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_user_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUserPage {
  /// Returns a new [AdminUserPage] instance.
  AdminUserPage({

    required  this.items,

    required  this.total,

    required  this.counts,

    required  this.clientBalances,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AdminUser> items;



      /// Всего по фильтру — для «Показано 8 из 130» и страниц
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;



  @JsonKey(
    
    name: r'counts',
    required: true,
    includeIfNull: false,
  )


  final AdminUserPageCounts counts;



      /// Сумма кошельков всех клиентов — плитка «Балансы клиентов»
          // minimum: 0
  @JsonKey(
    
    name: r'clientBalances',
    required: true,
    includeIfNull: false,
  )


  final int clientBalances;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUserPage &&
      other.items == items &&
      other.total == total &&
      other.counts == counts &&
      other.clientBalances == clientBalances;

    @override
    int get hashCode =>
        items.hashCode +
        total.hashCode +
        counts.hashCode +
        clientBalances.hashCode;

  factory AdminUserPage.fromJson(Map<String, dynamic> json) => _$AdminUserPageFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

