// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monitoring_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MonitoringProviderDtoImpl _$$MonitoringProviderDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$MonitoringProviderDtoImpl(
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      uptime: (json['uptime'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String? ?? '',
      status: json['status'] as String? ?? 'up',
      responseTime: (json['responseTime'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$MonitoringProviderDtoImplToJson(
        _$MonitoringProviderDtoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'slug': instance.slug,
      'uptime': instance.uptime,
      'category': instance.category,
      'status': instance.status,
      'responseTime': instance.responseTime,
    };

_$MonitoringCategoryDtoImpl _$$MonitoringCategoryDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$MonitoringCategoryDtoImpl(
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      providers: (json['providers'] as List<dynamic>?)
              ?.map((e) =>
                  MonitoringProviderDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$MonitoringCategoryDtoImplToJson(
        _$MonitoringCategoryDtoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'slug': instance.slug,
      'providers': instance.providers,
    };

_$MonitoringResponseDtoImpl _$$MonitoringResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$MonitoringResponseDtoImpl(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  MonitoringCategoryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$MonitoringResponseDtoImplToJson(
        _$MonitoringResponseDtoImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };
