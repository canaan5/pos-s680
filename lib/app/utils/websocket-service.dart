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

  void connect(String token, List<String> channels, UserModel user, {String? url}) {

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
      _subscribeToChannel(channel);
    }
  }

  void _subscribeToChannel(String channel) {
    final subscription = _client.newSubscription(channel);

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

        await UserProvider.methodChannel.invokeMethod('play-sound');

        TransactionModel transaction = TransactionModel.fromJson(data);

        transaction = transaction.copyWith(service: ServiceModel(slug: 'fundinginbound', name: 'FUNDINDG INBOUND'));

       log(transaction.toString());

        //Navigate to a screen to print
        if (onInflowTransaction != null) {
          onInflowTransaction!(transaction);
        }

      } else if (channel.startsWith("print_")) {

        String firstName = data['agent']['first_name'] ?? '';
        String lastName = data['agent']['last_name'] ?? '';
        String otherNames = data['agent']['other_names'] ?? '';
        String agentName = '$firstName $lastName $otherNames';
        String agentAddress = data['agent']['address'] ?? '';
        TransactionModel transaction = TransactionModel.fromJson(data);

        log(transaction.toString());

        if ( channel.endsWith('00052000306')){
          if ( transaction.service.slug == 'cashoutwithdrawal' ){
            await UserProvider.methodChannel.invokeMethod('print-cashout',
                PrintUtil.cashoutPrintData(_user!, transaction, address: agentAddress, agent: agentName, adminPrint: true));
          } else{

            String tid = 'N/A';
            if ( data['meta'] != null ){
              if (data['meta']['tid'] != null ){
                tid = data['meta']['tid'];
              }
            }

            await UserProvider.methodChannel.invokeMethod('print-transaction',
                PrintUtil.transactionPrintData(_user!, transaction, tid, address: agentAddress, agent: agentName, adminPrint: true));
          }
        }
        print("Unknown channel format: $channel");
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
