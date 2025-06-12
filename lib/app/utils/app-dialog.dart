import 'package:flutter/material.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-modal.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/loading.dart';
import 'package:toastification/toastification.dart';


class AppDialog {

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static void showLoading(BuildContext ctx) {
    showModalBottomSheet(
      isDismissible: false,
      isScrollControlled: true,
      context: ctx,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24)
        )
      ),
        builder: (context) => const Loading()
    );
  }

  // static void authorize(BuildContext ctx, Function onInput) {
  //   showModalBottomSheet(
  //     context: ctx,
  //     isScrollControlled: true,
  //     isDismissible: false,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(
  //             top: Radius.circular(10)
  //         )
  //     ),
  //     builder: (context) => PinInput(onInput: (pin) => onInput(pin)),
  //   );
  // }


  // static void confirmTransaction(BuildContext ctx, Function onConfirm, {String type = ''}) {
  //   showModalBottomSheet(
  //     context: ctx,
  //     isScrollControlled: true,
  //     isDismissible: false,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(
  //             top: Radius.circular(10)
  //         )
  //     ),
  //     builder: (context) => ConfirmTransaction(onConfirm: () => onConfirm(), type: type),
  //   );
  // }


  // static void selectDataPlan(BuildContext ctx, List<PackagesDto> plans, String type) {
  //   showModalBottomSheet(
  //     context: ctx,
  //     isScrollControlled: true,
  //     isDismissible: false,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(
  //             top: Radius.circular(10)
  //         )
  //     ),
  //     builder: (context) => SelectDataPlans(plans: plans, type: type),
  //   );
  // }


  static void openBottomSheet(BuildContext ctx, String title, Widget child, {double height = 75, resizable = true, canUpdateApp = false}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: resizable,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25)
        )
      ),
      builder: (context) => AppModalWidget(
        title: title,
        height: height,
        canUpdateApp: canUpdateApp,
        child: child
      ),
    );
  }

  static void showToast(context, ToastificationType type, String? message, {String title = "", int seconds = 4}) {

    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flat,
      title: Text(title.isNotEmpty ? title : type == ToastificationType.success ? 'Yay!' : 'Oops!'),
      description: Text(message ?? 'Something went wrong'),
      alignment: Alignment.topCenter,
      autoCloseDuration: Duration(seconds: seconds),
      animationBuilder: (
          context,
          animation,
          alignment,
          child,
          ) {
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      },
      borderRadius: BorderRadius.circular(12.0),
      showProgressBar: true,
      dragToClose: true,
    );
  }
}
