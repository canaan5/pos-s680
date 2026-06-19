// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'external_transfer_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExternalTransferRequest _$ExternalTransferRequestFromJson(
        Map<String, dynamic> json) =>
    ExternalTransferRequest(
      sourceAccountId: json['source_account_id'] as String,
      destinationAccountNumber: json['destination_account_number'] as String,
      destinationBankCode: json['destination_bank_code'] as String,
      destinationAccountName: json['destination_account_name'] as String,
      nameEnquiryRef: json['name_enquiry_ref'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      note: json['note'] as String?,
      transactionPin: json['transaction_pin'] as String,
    );

Map<String, dynamic> _$ExternalTransferRequestToJson(
        ExternalTransferRequest instance) =>
    <String, dynamic>{
      'source_account_id': instance.sourceAccountId,
      'destination_account_number': instance.destinationAccountNumber,
      'destination_bank_code': instance.destinationBankCode,
      'destination_account_name': instance.destinationAccountName,
      'name_enquiry_ref': instance.nameEnquiryRef,
      'amount': instance.amount,
      'currency': instance.currency,
      'note': instance.note,
      'transaction_pin': instance.transactionPin,
    };
