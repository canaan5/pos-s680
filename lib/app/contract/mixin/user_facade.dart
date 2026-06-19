import 'package:chopper/chopper.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/http/api/client/user/user_api_service.dart';
import 'package:kashpay_pos/app/http/api/exceptions/api_exception.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:kashpay_pos/app/model/transaction.dart';

import '../../model/service.dart';



@LazySingleton(as: IUserFacade)
class UserFacade with HttpHandlerMixin implements IUserFacade {

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> activate({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().activate(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> auth({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().auth(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> refresh({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().refresh(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> resolve({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().resolve(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> recover({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().recover(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> setPassword({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().setPassword(payload);

      if (result.isSuccessful) {
        return right(result.body ?? const {});
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> setPin({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().setPin(payload);

      if (result.isSuccessful) {
        return right(result.body ?? const {});
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> login({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().login(payload);

      if (result.isSuccessful) {
        return right(result.body ?? const {});
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> verifyPin({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().verifyPin(payload);

      if (result.isSuccessful) {
        return right(result.body ?? const {});
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> me() async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().me();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> balance() async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().balance();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, List<ServiceModel>>> services({String deviceId = ''}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().menu();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, List<TransactionModel>>> history({required Map<String, String> queries}) async {
    Response? result;
    try {
      final page = int.tryParse(queries['page'] ?? '1') ?? 1;
      final perPage = int.tryParse(queries['perPage'] ?? queries['per_page'] ?? '50') ?? 50;

      // Unified terminal feed (VAS + transfers + cashouts) in the business
      // TransactionData shape — same source as the History tab — so the home
      // recent-activity card shows all activity, not just cashouts.
      final result = await getIt<UserApiService>()
          .history(<String, dynamic>{'page': '$page', 'limit': '$perPage'});

      if (result.isSuccessful) {
        final body = result.body;
        final rows = body is List
            ? body
            : (body is Map && body['data'] is List ? body['data'] as List : const []);
        // Map each row defensively: a single malformed/unexpected row must not
        // throw and blank the entire home recent-activity card.
        final items = <TransactionModel>[];
        for (final r in rows) {
          try {
            items.add(_historyToTransaction((r as Map).cast<String, dynamic>()));
          } catch (_) {
            // Skip the bad row, keep the rest of the feed.
          }
        }
        return right(items);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  // Maps a device POS-transaction row into the firmware's TransactionModel for
  // history rendering. POS transactions are card cashouts; the slug drives the
  // cashout icon + auto-print path in the receipt screen.
  TransactionModel _toTransaction(Map<String, dynamic> r) {
    return TransactionModel(
      service: ServiceModel(slug: 'cashoutwithdrawal', name: (r['transaction_type'] ?? 'Cashout').toString()),
      provider: (r['card_type'] ?? '').toString(),
      amount: double.tryParse('${r['amount']}') ?? 0,
      charge: double.tryParse('${r['surcharge']}') ?? 0,
      reference: (r['rrn'] ?? r['id'] ?? '').toString(),
      stan: (r['stan'] ?? '').toString(),
      status: (r['status'] ?? '').toString(),
      responseCode: (r['response_code'] ?? '').toString(),
      responseMsg: (r['response_message'] ?? '').toString(),
      createdAt: (r['created_at'] ?? '').toString(),
      // Receipt meta uses the camelCase keys cashoutPrintData reads so a reprint
      // from history shows the same card detail as the live receipt. Keys the
      // backend row doesn't carry resolve to null and the printer skips them.
      meta: {
        'tid': r['tid'],
        'mid': r['mid'],
        'pan': r['card_pan'],
        'cardType': r['card_type'],
        'holderName': r['cardholder_name'],
        'aid': r['aid'],
        'authCode': r['auth_code'],
        'auth_code': r['auth_code'],
        'cashout_id': r['id'],
        'card_pan': r['card_pan'],
        'is_settled': r['is_settled'],
      },
    );
  }

  // Maps a unified /history row (business TransactionData shape: VAS, transfer,
  // or cashout) into the firmware's TransactionModel for the home recent-activity
  // card. Card detail lives under `metadata` for cashout rows.
  TransactionModel _historyToTransaction(Map<String, dynamic> r) {
    final category = (r['category'] ?? '').toString();
    final meta = (r['metadata'] is Map)
        ? (r['metadata'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    String name = (r['product_name'] ?? '').toString();
    if (name.isEmpty) {
      name = category == 'card_cashout'
          ? 'Cashout'
          : category
              .replaceFirst('business_', '')
              .replaceAll('_', ' ')
              .split(' ')
              .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
              .join(' ');
    }
    // Incoming money (account-number funding: NIP from other banks AND internal
    // Cashbridge transfers) posts as a `credit`. Render it as a cash-in
    // (fundinginbound) and surface the SENDER — for a credit row the counterparty
    // is the sender, while recipient_name is the business itself.
    final isCredit = (r['type'] ?? '').toString().toLowerCase() == 'credit';
    final slug = isCredit ? 'fundinginbound' : _normalizeServiceSlug(category);
    final partyName = isCredit
        ? (r['counterparty_name'] ?? r['recipient_name'] ?? '').toString()
        : (r['recipient_name'] ?? r['counterparty_name'] ?? '').toString();
    return TransactionModel(
      service: ServiceModel(slug: slug, name: name.isEmpty ? 'Transaction' : name),
      provider: (r['provider_name'] ?? '').toString(),
      amount: double.tryParse('${r['amount']}') ?? 0,
      charge: double.tryParse('${r['fee']}') ?? 0,
      reference: (r['reference'] ?? r['id'] ?? '').toString(),
      status: (r['status'] ?? '').toString(),
      recipient: partyName,
      accountName: partyName,
      bankName: isCredit
          ? (meta['sender_bank_name'] ?? '').toString()
          : (meta['recipient_bank_name'] ?? '').toString(),
      createdAt: (r['created_at'] ?? '').toString(),
      meta: meta,
    );
  }

  // Maps a unified-feed `category` (e.g. "business_airtime", "card_cashout",
  // "pos_settlement") onto the firmware's serviceIcons keys so the home
  // recent-activity card renders the right tinted glyph instead of the grey
  // fallback box. Unknown categories pass through unchanged (grey fallback).
  String _normalizeServiceSlug(String category) {
    if (category == 'card_cashout') return 'cashoutwithdrawal';
    var s = category.toLowerCase();
    if (s.startsWith('business_')) s = s.substring('business_'.length);
    switch (s) {
      case 'transfer':
        return 'banktransfer';
      case 'data':
        return 'internetdata';
      case 'pos_settlement':
      case 'settlement':
      case 'collection':
        return 'fundinginbound';
      default:
        return s; // airtime, internetdata, electricity, cabletv, betting, …
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> keyDownload({String processor = ''}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().keyDownload(processor);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> cashOut({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().cashOut(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> appUpdate({
    required String version,
    required int versionCode,
    required String appKey,
  }) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().appUpdate(version, versionCode, appKey);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> webToken() async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().webToken();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> reportLocation({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().reportLocation(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }
}
