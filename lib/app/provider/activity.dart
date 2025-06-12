import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/model/activity.dart';


final activityProvider = StateNotifierProvider<ActivityProvider, ActivityModel>((ref) => ActivityProvider(ActivityModel()));

class ActivityProvider extends StateNotifier<ActivityModel> {
  ActivityProvider(ActivityModel? initialLoading) : super(initialLoading ?? ActivityModel());

  void onDashboard(ActivityModel value) {
    state = state.copyWith(
      balance: value.balance,
      credit: value.credit,
      debit: value.debit,
      transactions: value.transactions,
      chart: value.chart,
    );
  }

  void onFilter(String value) {
    state = state.copyWith(
      filter: value
    );
  }

  void onLoading(bool value) {
    state = state.copyWith(
      loading: value
    );
  }
}
