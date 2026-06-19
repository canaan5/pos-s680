import 'package:json_annotation/json_annotation.dart';

part 'tv_providers_response.g.dart';

@JsonSerializable()
class TVProvidersResponse {
  // Assuming the API returns a list of strings or objects.
  // Based on current implementation it seems to return a list of provider objects
  // But let's check the service definition or existing code if possible.
  // For now I'll stick to a generic structure that can hold list of providers.

  @JsonKey(name: 'data')
  final List<TVProvider> providers;

  TVProvidersResponse({this.providers = const []});

  factory TVProvidersResponse.fromJson(Map<String, dynamic> json) =>
      _$TVProvidersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TVProvidersResponseToJson(this);
}

@JsonSerializable()
class TVProvider {
  final String code;
  final String name;

  TVProvider({required this.code, required this.name});

  factory TVProvider.fromJson(Map<String, dynamic> json) =>
      _$TVProviderFromJson(json);

  Map<String, dynamic> toJson() => _$TVProviderToJson(this);
}
