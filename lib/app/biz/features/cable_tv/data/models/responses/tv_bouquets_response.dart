import 'package:json_annotation/json_annotation.dart';
import '../tv_bouquet.dart';

part 'tv_bouquets_response.g.dart';

@JsonSerializable()
class TVBouquetsResponse {
  final String status;
  final String message;

  @JsonKey(name: 'data')
  final List<TVBouquet> bouquets;

  TVBouquetsResponse({
    required this.status,
    required this.message,
    this.bouquets = const [],
  });

  factory TVBouquetsResponse.fromJson(Map<String, dynamic> json) {
    List<TVBouquet> bouquets = [];

    // Iterate through keys to find the list of bouquets
    // The API returns keys like "dstv", "gotv" containing the list
    for (final key in json.keys) {
      final value = json[key];
      if (value is List && value.isNotEmpty) {
        // Check if the first item looks like a bouquet map or if it's the list we want
        try {
          bouquets = value
              .map((e) => TVBouquet.fromJson(e as Map<String, dynamic>))
              .toList();
          if (bouquets.isNotEmpty) break; // Found the list
        } catch (_) {
          // Ignore if parsing fails, might be "showmax": [] empty list or other keys
          continue;
        }
      }
    }

    return TVBouquetsResponse(
      status:
          'success', // Dummy status as API doesn't return it in this endpoint
      message: 'Bouquets fetched',
      bouquets: bouquets,
    );
  }

  Map<String, dynamic> toJson() => _$TVBouquetsResponseToJson(this);
}
