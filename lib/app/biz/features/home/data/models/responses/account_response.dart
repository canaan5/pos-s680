import 'package:json_annotation/json_annotation.dart';

part 'account_response.g.dart';

@JsonSerializable()
class AccountResponse {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'account_name')
  final String accountName;

  @JsonKey(name: 'available_balance')
  final String availableBalance;

  @JsonKey(name: 'currency')
  final String currency;

  @JsonKey(name: 'status')
  final String status;

  @JsonKey(name: 'is_default')
  final bool isDefault;

  AccountResponse({
    required this.id,
    required this.accountNumber,
    required this.accountName,
    required this.availableBalance,
    required this.currency,
    required this.status,
    required this.isDefault,
  });

  factory AccountResponse.fromJson(Map<String, dynamic> json) =>
      _$AccountResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AccountResponseToJson(this);

  /// Convert balance string to double for display
  double get balanceAsDouble {
    try {
      return double.parse(availableBalance);
    } catch (e) {
      return 0.0;
    }
  }
}
