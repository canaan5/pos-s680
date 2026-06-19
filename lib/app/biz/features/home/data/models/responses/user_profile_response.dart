import 'package:json_annotation/json_annotation.dart';

part 'user_profile_response.g.dart';

@JsonSerializable()
class UserProfileResponse {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'first_name')
  final String? firstName;

  @JsonKey(name: 'last_name')
  final String? lastName;

  @JsonKey(name: 'phone_number')
  final String phoneNumber;

  @JsonKey(name: 'email')
  final String? email;

  @JsonKey(name: 'username')
  final String? username;

  @JsonKey(name: 'profile_photo')
  final String? profilePhoto;

  @JsonKey(name: 'kyc_level', defaultValue: 0)
  final int kycLevel;

  @JsonKey(name: 'kyc_status')
  final String kycStatus;

  @JsonKey(name: 'address')
  final String? address;

  // Structured address fields (from Tier 3 KYC / registration flow)
  @JsonKey(name: 'address_street')
  final String? addressStreet;

  @JsonKey(name: 'address_apartment')
  final String? addressApartment;

  @JsonKey(name: 'address_city')
  final String? addressCity;

  @JsonKey(name: 'address_state')
  final String? addressState;

  @JsonKey(name: 'address_lga')
  final String? addressLga;

  @JsonKey(name: 'address_zip_code')
  final String? addressZipCode;

  @JsonKey(name: 'address_country')
  final String? addressCountry;

  UserProfileResponse({
    required this.id,
    this.firstName,
    this.lastName,
    required this.phoneNumber,
    this.email,
    this.username,
    this.profilePhoto,
    this.kycLevel = 0,
    required this.kycStatus,
    this.address,
    this.addressStreet,
    this.addressApartment,
    this.addressCity,
    this.addressState,
    this.addressLga,
    this.addressZipCode,
    this.addressCountry,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$UserProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileResponseToJson(this);

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return firstName ?? lastName ?? username ?? 'User';
  }
}
