import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';

/// A single transaction row mirroring the Cashbridge Business app's
/// `TransactionListItem`: a service badge, title + service subtitle, and the
/// amount (status-coloured) with the time underneath. Shared by the history
/// groups so the POS reads identically to the business app.
class TransactionRow extends ConsumerWidget {
  const TransactionRow({super.key, required this.tx, this.showTime = true});

  final TransactionModel tx;
  final bool showTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appProvider).theme == ThemeMode.dark;
    final amountFmt = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

    Color amountColour = errorColour;
    if (tx.status.toUpperCase() == 'SUCCESSFUL') {
      amountColour = successColour;
    } else if (tx.status.toUpperCase() == 'PENDING') {
      amountColour = warningColour[7]!;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TransactionDetail(transaction: tx)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: AppUtil.serviceIcons(ref)[tx.service.slug] ??
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? darkColor[8] : const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(tx),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
                    color: isDark ? darkColor[3] : const Color(0xFF010101),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tx.service.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC3C3C3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountFmt.format(tx.amount),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: amountColour,
                ),
              ),
              if (showTime) ...[
                const SizedBox(height: 2),
                Text(
                  _shortTime(tx.createdAt),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC3C3C3),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _title(TransactionModel tx) {
    final slug = tx.service.slug.toLowerCase();
    String title = tx.service.name;

    if (slug == 'banktransfer' || slug == 'transfer' || slug == 'fundinginbound') {
      title = tx.accountName.isNotEmpty ? tx.accountName : title;
    } else if (['airtime', 'internetdata', 'internet-data'].contains(slug)) {
      title = tx.recipient.isNotEmpty ? tx.recipient : title;
    } else if (['electricity', 'cabletv', 'power', 'tv'].contains(slug)) {
      title = tx.accountName.isNotEmpty
          ? tx.accountName
          : (tx.recipient.isNotEmpty ? tx.recipient : title);
    }

    return title;
  }

  String _shortTime(String iso) {
    try {
      return DateFormat('h:mma')
          .format(DateTime.parse(iso).toLocal())
          .toLowerCase();
    } catch (_) {
      return '';
    }
  }
}
