import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';

/// Always-visible amount keypad for the cashout flow. Builds the amount in
/// minor units (kobo) as the operator types and reports every change live via
/// [onInput], so the parent's display and Pay button stay in sync without a
/// separate confirm step.
class AmountInput extends ConsumerStatefulWidget {
  final Function onInput;

  const AmountInput({required this.onInput, super.key});

  @override
  AmountInputState createState() => AmountInputState();
}

class AmountInputState extends ConsumerState<AmountInput> {
  String amount = '0.00';

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final light = app.theme == ThemeMode.light;

    return Column(
      children: [
        Expanded(child: _row(['1', '2', '3'], light)),
        Expanded(child: _row(['4', '5', '6'], light)),
        Expanded(child: _row(['7', '8', '9'], light)),
        Expanded(
          child: Row(
            children: [
              _actionKey(
                icon: Icons.refresh,
                onTap: clear,
                light: light,
                semantic: 'Clear amount',
              ),
              _digitKey('0', light),
              _actionKey(
                icon: Icons.backspace_outlined,
                onTap: deleteLastInput,
                light: light,
                semantic: 'Delete',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(List<String> values, bool light) {
    return Row(children: [for (final v in values) _digitKey(v, light)]);
  }

  Widget _digitKey(String value, bool light) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: light ? const Color(0xFFF7F7F7) : darkColor[9],
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => input(value),
            child: Center(
              child: Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: light ? const Color(0xFF010101) : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionKey({
    required IconData icon,
    required VoidCallback onTap,
    required bool light,
    required String semantic,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Semantics(
          label: semantic,
          button: true,
          child: Material(
            color: light ? const Color(0xFFF1F1F1) : darkColor[8],
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Center(
                child: Icon(icon, size: 22, color: light ? darkColor[6] : Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void input(String value) {
    var newAmount = amount.replaceAll('.', '');

    // if amount is 0 and input is 0 return
    if (newAmount == '000' && value == '0') return;

    if (newAmount.substring(0, 1) == '0') {
      newAmount = '${newAmount.substring(1)}$value';
    } else {
      newAmount = '$newAmount$value';
    }

    newAmount = '${newAmount.substring(0, newAmount.length - 2)}.${newAmount.substring(newAmount.length - 2)}';

    // validate maximum amount allowed
    if (double.parse(newAmount) > 1000000) return;

    setState(() {
      amount = newAmount;
    });
    widget.onInput(amount);
  }

  void deleteLastInput() {
    var newAmount = amount.replaceAll('.', '');

    if (newAmount == '000') {
      return;
    } else if (newAmount.substring(0, 2) == '00') {
      newAmount = '000';
    } else if (newAmount.substring(0, 1) == '0') {
      newAmount = '00${amount.substring(3)}';
    } else {
      newAmount = newAmount.substring(0, newAmount.length - 1);
    }

    if (newAmount.length < 3) {
      newAmount = newAmount.padLeft(3, '0');
    }

    newAmount = '${newAmount.substring(0, newAmount.length - 2)}.${newAmount.substring(newAmount.length - 2)}';

    setState(() {
      amount = newAmount;
    });
    widget.onInput(amount);
  }

  void clear() {
    setState(() {
      amount = '0.00';
    });
    widget.onInput(amount);
  }
}
