import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/screen/activity.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../provider/app.dart';

class AmountInput extends ConsumerStatefulWidget {
  final Function onInput;

  const AmountInput({required this.onInput, super.key,});

  @override
  AmountInputState createState() => AmountInputState();
}

class AmountInputState extends ConsumerState<AmountInput> {

  final cFormatter = NumberFormat.simpleCurrency(name: '', decimalDigits: 2);
  String amount = '0.00';

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);

    return GestureDetector(
      onTap: () => showKeys(),
      child: Container(
        width: 100.w,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(color: (app.theme == ThemeMode.light ? darkColor[2] : darkColor[6]) as Color, width: 1),
          borderRadius: BorderRadius.circular(10)
        ),
        child: Text("N${amount == '0.00' ? '0.00' : cFormatter.format(double.parse(amount))}",
            style: TextStyle(fontSize: 38, color: amount == '0.00' ? app.theme == ThemeMode.light ? darkColor[4] : darkColor[6] : app.theme == ThemeMode.light ? darkColor : darkColor[3], fontWeight: FontWeight.w900),
            textAlign: TextAlign.center),
      ),
    );
  }

  void showKeys() {
    showModalBottomSheet(
        isDismissible: false,
        context: context,
        builder: (context) => Container(
          height: 45.h,
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for(var i in ['1', '2', '3'])
                      getInputWidget(i),
                  ],
                ),
              ),

              Expanded(
                child: Row(
                  children: [
                    for(var i in ['4', '5', '6'])
                      getInputWidget(i),
                  ],
                ),
              ),

              Expanded(
                child: Row(
                  children: [
                    for(var i in ['7', '8', '9'])
                      getInputWidget(i),
                  ],
                ),
              ),


              Expanded(
                child: Row(
                  children: [
                    getDeleteIcon(),

                    getInputWidget('0'),

                    getOkIcon(),
                  ],
                ),
              )
            ],
          ),
        )
    );
  }

  Widget getInputWidget( String value ) {
    final app = ref.watch(appProvider);
    return Expanded(
        child: InkWell(
          onTap: () => input(value),
          child: Container(
              margin: const EdgeInsets.all(5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: app.theme == ThemeMode.light ? Colors.white : darkColor,
                  border: Border.all(color: primaryColour[3]!, width: .4),
                  borderRadius: BorderRadius.circular(10)
              ),
              child: Text(value, style: GoogleFonts.manrope(fontSize: 25, color: app.theme == ThemeMode.light ? darkColor : Colors.white, fontWeight: FontWeight.w900))
          ),
        )
    );
  }

  Widget getOkIcon() {
    return Expanded(
        child: InkWell(
          onTap: () {
            widget.onInput(amount);
            Navigator.of(context).maybePop();
          },
          child: Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: successColour,
                  borderRadius: BorderRadius.circular(5)
              ),
              child: const Icon(Icons.check, color: Colors.white, weight: 5)
          ),
        )
    );
  }

  Widget getDeleteIcon() {
    return Expanded(
        child: InkWell(
          onTap: () => deleteLastInput(),
          child: Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: errorColour,
                  // border: Border.all(color: Constants.darkPrimary[20] as Color)
                  borderRadius: BorderRadius.circular(5)
              ),
              child: const Icon(Icons.backspace_sharp, color: Colors.white)
          ),
        )
    );
  }

  void input( String value ) {
    var newAmount = amount.replaceAll('.', '');

    // if amount is 0 and input is 0 return
    if (newAmount == '000' && value == '0' ) return;

    if ( newAmount.substring(0, 1) == '0') {
      newAmount = '${newAmount.substring(1)}$value';
    }
    else {
      newAmount = '$newAmount$value';
    }

    newAmount = '${newAmount.substring(0, newAmount.length - 2)}.${newAmount.substring(newAmount.length - 2)}';

    // validate maximum amount allowed
    if ( double.parse(newAmount) > 1000000) return;

    setState(() {
      amount = newAmount;
    });
  }

  void deleteLastInput() {
    var newAmount = amount.replaceAll('.', '');

    if ( newAmount == '000') {
      return;
    }
    else if ( newAmount.substring(0, 2) == '00') {
      newAmount = '000';
    }
    else if ( newAmount.substring(0, 1) == '0') {
      newAmount = '00${amount.substring(3)}';
    }
    else {
      newAmount = newAmount.substring(0, newAmount.length - 1);
    }

    if ( newAmount.length < 3 ) {
      newAmount = newAmount.padLeft(3, '0');
    }

    newAmount = '${newAmount.substring(0, newAmount.length - 2)}.${newAmount.substring(newAmount.length - 2)}';

    setState(() {
      amount = newAmount;
    });
  }
}