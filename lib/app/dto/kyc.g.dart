// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kyc.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$KycDtoImpl _$$KycDtoImplFromJson(Map<String, dynamic> json) => _$KycDtoImpl(
      name: json['name'] as String? ?? '',
      tier: json['tier'] as String? ?? '',
      dailyLimit: (json['dailyLimit'] as num?)?.toInt() ?? 0,
      singleCredit: (json['singleCredit'] as num?)?.toInt() ?? 0,
      singleDebit: (json['singleDebit'] as num?)?.toInt() ?? 0,
      maxBalance: (json['maxBalance'] as num?)?.toInt() ?? 0,
      requirements: json['requirements'] as String? ?? '',
      benefits: json['benefits'] as String? ?? '',
    );

Map<String, dynamic> _$$KycDtoImplToJson(_$KycDtoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'tier': instance.tier,
      'dailyLimit': instance.dailyLimit,
      'singleCredit': instance.singleCredit,
      'singleDebit': instance.singleDebit,
      'maxBalance': instance.maxBalance,
      'requirements': instance.requirements,
      'benefits': instance.benefits,
    };
