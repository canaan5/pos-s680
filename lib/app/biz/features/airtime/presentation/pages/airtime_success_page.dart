import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/models/timeline_event.dart';
import '../providers/airtime_provider.dart';

class AirtimeSuccessPage extends ConsumerWidget {
  final double amount;
  final String phoneNumber;
  final String providerName;
  final List<Map<String, dynamic>>? timeline;

  const AirtimeSuccessPage({
    super.key,
    required this.amount,
    required this.phoneNumber,
    required this.providerName,
    this.timeline,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Convert timeline from JSON to TimelineEvent objects
    final List<TimelineEvent>? timelineEvents = timeline
        ?.map((item) => TimelineEvent.fromJson(item))
        .toList();

    return GeneralSuccessPage(
      title: 'Airtime Purchase\nSuccessful!',
      description: 'You have successfully sent airtime',
      amount: amount,
      recipient: '$phoneNumber ($providerName)',
      recipientLabel: 'You have successfully sent airtime to',
      showBeneficiarySave: true,
      timeline: timelineEvents,
      onBeneficiarySave: (value) {
        // TODO: Implement save beneficiary logic
      },
      onShare: () {
        // TODO: Implement share logic
      },
      onDone: () {
        ref.read(airtimeProvider.notifier).reset();
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
  }
}
