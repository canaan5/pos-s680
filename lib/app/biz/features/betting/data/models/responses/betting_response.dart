import 'package:json_annotation/json_annotation.dart';

part 'betting_response.g.dart';

@JsonSerializable()
class BettingResponse {
  final num? amountPaid;
  final String? customerReference;
  final String? bankReference;
  final String? status;
  final String? paidAt;
  final String? isSuccessful;
  final String? id;
  final List<Map<String, dynamic>>? timeline;

  BettingResponse({
    this.amountPaid,
    this.customerReference,
    this.bankReference,
    this.status,
    this.paidAt,
    this.isSuccessful,
    this.id,
    this.timeline,
  });

  factory BettingResponse.fromJson(Map<String, dynamic> json) =>
      _$BettingResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BettingResponseToJson(this);
}
