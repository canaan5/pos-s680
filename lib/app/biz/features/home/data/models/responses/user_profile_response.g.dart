// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileResponse _$UserProfileResponseFromJson(Map<String, dynamic> json) =>
    UserProfileResponse(
      id: json['id'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phoneNumber: json['phone_number'] as String,
      email: json['email'] as String?,
      username: json['username'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      kycLevel: (json['kyc_level'] as num?)?.toInt() ?? 0,
      kycStatus: json['kyc_status'] as String,
      address: json['address'] as String?,
      addressStreet: json['address_street'] as String?,
      addressApartment: json['address_apartment'] as String?,
      addressCity: json['address_city'] as String?,
      addressState: json['address_state'] as String?,
      addressLga: json['address_lga'] as String?,
      addressZipCode: json['address_zip_code'] as String?,
      addressCountry: json['address_country'] as String?,
    );

Map<String, dynamic> _$UserProfileResponseToJson(
        UserProfileResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'phone_number': instance.phoneNumber,
      'email': instance.email,
      'username': instance.username,
      'profile_photo': instance.profilePhoto,
      'kyc_level': instance.kycLevel,
      'kyc_status': instance.kycStatus,
      'address': instance.address,
      'address_street': instance.addressStreet,
      'address_apartment': instance.addressApartment,
      'address_city': instance.addressCity,
      'address_state': instance.addressState,
      'address_lga': instance.addressLga,
      'address_zip_code': instance.addressZipCode,
      'address_country': instance.addressCountry,
    };
