//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_support_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSupportSummary {
  /// Returns a new [AdminSupportSummary] instance.
  AdminSupportSummary({

    required  this.open,

    required  this.closed,

    required  this.rating,

    required  this.rated,
  });

  @JsonKey(
    
    name: r'open',
    required: true,
    includeIfNull: false,
  )


  final int open;



  @JsonKey(
    
    name: r'closed',
    required: true,
    includeIfNull: false,
  )


  final int closed;



      /// Средняя оценка закрытых, 1–5 с точностью 0,1; null — оценок нет
  @JsonKey(
    
    name: r'rating',
    required: true,
    includeIfNull: true,
  )


  final num? rating;



      /// Сколько обращений оценено
  @JsonKey(
    
    name: r'rated',
    required: true,
    includeIfNull: false,
  )


  final int rated;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminSupportSummary &&
      other.open == open &&
      other.closed == closed &&
      other.rating == rating &&
      other.rated == rated;

    @override
    int get hashCode =>
        open.hashCode +
        closed.hashCode +
        (rating == null ? 0 : rating.hashCode) +
        rated.hashCode;

  factory AdminSupportSummary.fromJson(Map<String, dynamic> json) => _$AdminSupportSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSupportSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

