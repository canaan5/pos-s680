import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/provider/user.dart';

/// POS replacement for the business app's `dashboard_provider`. On the terminal
/// there is no business/account picker — the device token resolves a single
/// owning business + wallet — so these surface the terminal's own state from the
/// POS [userProvider] (fed by GET /me and GET /balance) instead of the business
/// dashboard endpoints.
///
/// [defaultAccountProvider.id] is intentionally empty: the ported VAS/transfer
/// services pass it as the `accountId` query param, which the device backend
/// ignores (it resolves the wallet from the token).

final defaultAccountProvider = FutureProvider<AccountResponse?>((ref) async {
  final u = ref.watch(userProvider);
  return AccountResponse(
    id: '',
    accountNumber: u.accountNumber,
    accountName: u.businessName,
    availableBalance: u.balance.toStringAsFixed(2),
    currency: 'NGN',
    status: u.terminalStatus.isEmpty ? 'active' : u.terminalStatus,
    isDefault: true,
  );
});

final userProfileProvider = FutureProvider<UserProfileResponse?>((ref) async {
  final u = ref.watch(userProvider);
  return UserProfileResponse(
    id: '',
    firstName: u.firstName.isEmpty ? u.businessName : u.firstName,
    lastName: u.otherNames,
    phoneNumber: u.phone,
    email: u.email,
    kycLevel: 0,
    kycStatus: 'verified',
  );
});
