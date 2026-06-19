import 'package:json_annotation/json_annotation.dart';

part 'betting_provider_response.g.dart';

@JsonSerializable(createFactory: false)
class BettingProviderResponse {
  @JsonKey(name: 'data')
  final List<BettingProvider> providers;
  final String status;
  final String message;

  BettingProviderResponse({
    this.providers = const [],
    this.status = 'success',
    this.message = '',
  });

  factory BettingProviderResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String?;
    final message = json['message'] as String?;

    // The API returns 'providers' directly
    final providerList =
        (json['providers'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final providers = providerList.map((code) {
      return BettingProvider(code: code, name: code);
    }).toList();

    return BettingProviderResponse(
      status: status ?? 'success',
      message: message ?? '',
      providers: providers,
    );
  }

  Map<String, dynamic> toJson() => _$BettingProviderResponseToJson(this);
}

@JsonSerializable()
class BettingProvider {
  final String code;
  final String name;

  BettingProvider({required this.code, required this.name});

  factory BettingProvider.fromJson(Map<String, dynamic> json) =>
      _$BettingProviderFromJson(json);

  Map<String, dynamic> toJson() => _$BettingProviderToJson(this);
}
