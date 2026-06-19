import 'package:json_annotation/json_annotation.dart';

part 'electricity_provider_response.g.dart';

@JsonSerializable()
class ElectricityProviderResponse {
  @JsonKey(name: 'data')
  final List<ElectricityProvider> providers;
  final String status;
  final String message;

  ElectricityProviderResponse({
    this.providers = const [],
    this.status = 'success',
    this.message = '',
  });

  factory ElectricityProviderResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String?;
    final message = json['message'] as String?;
    // The API returns 'discos' directly at the root, not wrapped in 'data'
    final discos =
        (json['discos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
        [];

    final providers = discos.map((code) {
      final name = _providerNames[code] ?? code;
      return ElectricityProvider(code: code, name: name);
    }).toList();

    return ElectricityProviderResponse(
      status: status ?? 'success',
      message: message ?? '',
      providers: providers,
    );
  }

  static const Map<String, String> _providerNames = {
    'ABUJA': 'Abuja Electricity (AEDC)',
    'EKO': 'Eko Electricity (EKEDC)',
    'IKEJA': 'Ikeja Electric (IE)',
    'IBADAN': 'Ibadan Electricity (IBEDC)',
    'ENUGU': 'Enugu Electricity (EEDC)',
    'PH': 'Port Harcourt Electricity (PHED)',
    'JOS': 'Jos Electricity (JED)',
    'KADUNA': 'Kaduna Electricity (KAEDCO)',
    'KANO': 'Kano Electricity (KEDCO)',
    'APLE': 'Aba Power (APLE)',
    'BENIN': 'Benin Electricity (BEDC)',
    'YOLA': 'Yola Electricity (YEDC)',
  };

  Map<String, dynamic> toJson() => _$ElectricityProviderResponseToJson(this);
}

@JsonSerializable()
class ElectricityProvider {
  final String code;
  final String name;

  ElectricityProvider({required this.code, required this.name});

  factory ElectricityProvider.fromJson(Map<String, dynamic> json) =>
      _$ElectricityProviderFromJson(json);

  Map<String, dynamic> toJson() => _$ElectricityProviderToJson(this);
}
