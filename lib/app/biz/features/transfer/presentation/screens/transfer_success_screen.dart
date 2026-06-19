import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/timeline_event.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/network/dio_provider.dart';
import '../providers/transfer_provider.dart';
import '../../../home/presentation/widgets/transaction_models.dart';
import '../../../home/data/models/responses/dashboard_response.dart';
import '../../../home/presentation/pages/transaction_details_page.dart';

class TransferSuccessScreen extends ConsumerWidget {
  const TransferSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transferState = ref.watch(transferProvider);
    final result = transferState.transferResult;

    // Fallback if accessed without result (shouldn't happen in flow)
    if (result == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Construct Timeline
    final timeline = [
      TimelineEvent(
        title: 'Your transfer has been initiated',
        timestamp: _formatTime(result.createdAt),
        status: 'completed',
      ),
      TimelineEvent(
        title: 'Your account has been debited',
        timestamp: _formatTime(result.createdAt),
        status: 'completed',
      ),
      TimelineEvent(
        title: 'Transfer sent to receiving bank',
        timestamp: _formatTime(result.createdAt),
        status: 'completed',
      ),
    ];

    return GeneralSuccessPage(
      title: 'Transfer Successful!',
      description: 'Transfer completed',
      amount: result.amount,
      recipient: result.recipientName,
      recipientLabel: 'You successfully sent',
      timeline: timeline,
      showBeneficiarySave: true,
      onBeneficiarySave: (save) {
        if (save) {
          final validatedAccount = transferState.validatedAccount;
          if (validatedAccount != null) {
            ref
                .read(transferProvider.notifier)
                .saveBeneficiary(
                  accountNumber: validatedAccount.accountNumber,
                  accountName: validatedAccount.accountName,
                  bankName: validatedAccount.bankName,
                  bankCode: validatedAccount.bankCode,
                );
          }
        }
      },
      onDone: () {
        // Navigate FIRST, then reset — resetting first makes transferResult
        // null which triggers a rebuild + pop that kills the new route.
        final navigator = navigatorKey.currentState;
        if (navigator != null) {
          navigator.pushNamedAndRemoveUntil('/home', (route) => false);
        }
        // Reset state after navigation so widget tree is already gone
        ref.read(transferProvider.notifier).reset();
      },
      onShare: () {
        // Build a Transaction model from TransferResponse to use the
        // properly designed TransactionDetailsPage receipt.
        DateTime parsedDate;
        try {
          parsedDate = DateTime.parse(result.createdAt);
        } catch (_) {
          parsedDate = DateTime.now();
        }

        final transaction = Transaction(
          id: result.transactionReference,
          type: TransactionType.moneySent,
          title: result.recipientName,
          subtitle: 'Transfer',
          amount: result.amount,
          date: parsedDate,
          serviceName: transferState.validatedAccount?.bankName,
          rawData: TransactionData(
            id: result.transactionReference,
            reference: result.transactionReference,
            type: 'OUTWARD_TRANSFER',
            amount: result.amount.toString(),
            fee: result.fee.toString(),
            currency: 'NGN',
            description: transferState.note ?? 'Transfer',
            status: result.status,
            recipientName: result.recipientName,
            recipientAccount: result.recipientAccount,
            recipientBankName: transferState.validatedAccount?.bankName,
            recipientBankCode: transferState.selectedBankCode,
            createdAt: parsedDate,
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TransactionDetailsPage(transaction: transaction),
          ),
        );
      },
    );
  }

  String _formatTime(String isoString) {
    try {
      final date = DateTime.parse(isoString).toLocal();
      return DateFormat('h:mm a').format(date);
    } catch (e) {
      return '';
    }
  }
}
