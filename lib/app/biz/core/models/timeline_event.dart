import 'package:json_annotation/json_annotation.dart';

part 'timeline_event.g.dart';

@JsonSerializable()
class TimelineEvent {
  @JsonKey(name: 'title')
  final String title;

  @JsonKey(name: 'timestamp')
  final String timestamp;

  @JsonKey(name: 'status')
  final String status;

  TimelineEvent({
    required this.title,
    required this.timestamp,
    required this.status,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) =>
      _$TimelineEventFromJson(json);

  Map<String, dynamic> toJson() => _$TimelineEventToJson(this);

  bool get isCompleted => status == 'completed';
}
