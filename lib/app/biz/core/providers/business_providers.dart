import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/provider/user.dart';

/// POS shim for the business app's multi-business context.
///
/// A terminal is bound to exactly one business (derived from the device token),
/// so there is no business picker. The ported history providers watch
/// [activeBusinessIdProvider] only to know "which business's feed to show" and to
/// re-fetch when it changes — here it tracks the terminal identity, so the feed
/// loads once `/me` has populated the terminal id and never thrashes.
final activeBusinessIdProvider = Provider<String?>((ref) {
  final u = ref.watch(userProvider);
  final id = u.tid.isNotEmpty ? u.tid : u.serial;
  return id.isEmpty ? 'device' : id;
});
