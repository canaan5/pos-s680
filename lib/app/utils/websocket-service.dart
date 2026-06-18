import 'dart:convert';
import 'dart:developer';

import 'package:centrifuge/centrifuge.dart';
import 'package:kashpay_pos/app/model/service.dart';
import 'package:kashpay_pos/app/utils/printUtil.dart';

import '../model/transaction.dart';
import '../model/user.dart';
import '../provider/user.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  static WebSocketService get instance => _instance;

  WebSocketService._internal();

  void Function(TransactionModel transaction)? onInflowTransaction;

  /// Owner remote-management commands delivered on the control_{serial} channel
  /// (block, unblock, logout, feature_update, pin_reset, password_reset,
  /// config_refresh). The data map carries the raw payload (e.g. the command's
  /// disabled_features list). Wired in UserProvider.webToken.
  void Function(String command, Map<String, dynamic> data)? onControlCommand;

  late Client _client;
  final Map<String, Subscription> _subscriptions = {};

  // Fallback Centrifugo endpoint; overridden by the url the backend returns
  // from GET /v1/business/pos/ws-token.
  String _url = "ws://54.166.0.113:8000/connection/websocket?format=protobuf";

  bool _isConnected = false;
  UserModel? _user;

  void connect(String token, List<String> channels, UserModel user,
      {String? url, Map<String, String> tokens = const {}}) {

    _user = user;
    if (url != null && url.isNotEmpty) {
      _url = url;
    }
    _client = createClient(
      _url,
      ClientConfig(token: token),
    );

    _client.connected.listen((event) {
      _isConnected = true;
      print("WebSocket connected");
    });

    _client.disconnected.listen((event) {
      _isConnected = false;
      print("WebSocket disconnected: ${event.reason}");
    });

    _client.error.listen((event) {
      print("WebSocket error: ${event.error}");
    });

    _client.connect();

    for (var channel in channels) {
      _subscribeToChannel(channel, tokens[channel]);
    }
  }

  void _subscribeToChannel(String channel, [String? subToken]) {
    // Subscribe WITH the per-channel subscription token when the backend issued
    // one (binds the subscription to this device's identity). Falls back to a
    // tokenless subscribe for older backends that don't return tokens.
    final subscription = (subToken != null && subToken.isNotEmpty)
        ? _client.newSubscription(channel, SubscriptionConfig(token: subToken))
        : _client.newSubscription(channel);

    subscription.publication.listen((event) {
      final message = jsonDecode(utf8.decode(event.data));
      log('[$channel] message::: $message');

      handleTransactionUpdate(channel, message);
    });

    subscription.subscribed.listen((_) {
      print("Subscribed to channel $channel");
    });

    subscription.error.listen((e) {
      print("Failed to subscribe to $channel: $e");
    });

    subscription.subscribe();
    _subscriptions[channel] = subscription;
  }

  void handleTransactionUpdate(String channel, Map<String, dynamic> data) async {
    try {
      if (channel.startsWith("inflow_")) {

        // Audible alert: announce the payment by voice when the terminal has a
        // TTS engine ("Payment of 200 naira received from Canaan"), otherwise
        // fall back to the 2-second beep. Either way the operator is alerted.
        await _announceInflow(data);

        TransactionModel transaction = TransactionModel.fromJson(data);

        transaction = transaction.copyWith(service: ServiceModel(slug: 'fundinginbound', name: 'FUNDINDG INBOUND'));

       log(transaction.toString());

        //Navigate to a screen to print
        if (onInflowTransaction != null) {
          onInflowTransaction!(transaction);
        }

      } else if (channel.startsWith("print_")) {
        // Receipt (re)print pushed by the backend (owner reprint, or an admin
        // print). The payload is a TransactionModel plus an optional `agent`
        // object for the receipt header; route by the service slug.
        final agent = (data['agent'] is Map) ? data['agent'] as Map : const {};
        final firstName = (agent['first_name'] ?? '').toString();
        final lastName = (agent['last_name'] ?? '').toString();
        final otherNames = (agent['other_names'] ?? '').toString();
        final agentName =
            [firstName, lastName, otherNames].where((p) => p.isNotEmpty).join(' ');
        final agentAddress = (agent['address'] ?? '').toString();

        final transaction = TransactionModel.fromJson(data);
        log(transaction.toString());

        if (transaction.service.slug == 'cashoutwithdrawal') {
          await UserProvider.methodChannel.invokeMethod('print-cashout',
              PrintUtil.cashoutPrintData(_user!, transaction, address: agentAddress, agent: agentName, adminPrint: true));
        } else {
          String tid = 'N/A';
          final meta = data['meta'];
          if (meta is Map && meta['tid'] != null) {
            tid = meta['tid'].toString();
          }
          await UserProvider.methodChannel.invokeMethod('print-transaction',
              PrintUtil.transactionPrintData(_user!, transaction, tid, address: agentAddress, agent: agentName, adminPrint: true));
        }
      } else if (channel.startsWith("control_")) {
        // Owner remote-management command. The server-side state change is the
        // source of truth (status/feature gates run on every request); this
        // push only makes the device react immediately.
        final command = (data['command'] ?? '').toString();
        log('[control] command: $command');
        if (onControlCommand != null) {
          onControlCommand!(command, data);
        }
      }
    } catch (e) {
      print("Native channel error: $e");
    }
  }

  /// Speaks the cash-in announcement on the native side, falling back to the
  /// 2-second beep when the terminal has no TTS engine (or speak fails). The
  /// backend supplies a ready-to-speak line in `meta.voice`; we reconstruct one
  /// from amount + sender if it's absent (older backend).
  Future<void> _announceInflow(Map<String, dynamic> data) async {
    String voice = '';
    final meta = data['meta'];
    if (meta is Map && meta['voice'] != null) {
      voice = meta['voice'].toString();
    }
    if (voice.isEmpty) {
      final amount = (data['amount'] is num) ? data['amount'] as num : 0;
      final sender = (data['account_name'] ?? '').toString();
      voice = 'Payment of ${amount.toStringAsFixed(0)} naira'
          '${sender.isNotEmpty ? ' received from $sender' : ' received'}';
    }
    try {
      await UserProvider.methodChannel.invokeMethod('speak', {'text': voice});
    } catch (_) {
      // No TTS engine / speak failed → guarantee the 2-second beep alert.
      await UserProvider.methodChannel.invokeMethod('play-sound');
    }
  }

  void disconnect() {
    if (_isConnected) {
      for (var sub in _subscriptions.values) {
        sub.unsubscribe();
      }
      _subscriptions.clear();
      _client.disconnect();
      print("Disconnected WebSocket and unsubscribed from all channels");
    }
  }
}
