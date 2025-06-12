import 'dart:async';
import 'dart:convert';

import 'package:chopper/chopper.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/prefs.dart';

typedef JsonFactory<T> = T Function(Map<String, dynamic> json);

class JsonSerializableConverter extends JsonConverter
    implements Converter, ErrorConverter {
  final Map<Type, JsonFactory> factories;

  const JsonSerializableConverter(this.factories);

  T? _decodeMap<T>(Map<String, dynamic> values) {
    /// Get jsonFactory using Type parameters
    /// if not found or invalid, throw error or return null
    final jsonFactory = factories[T];
    if (jsonFactory == null || jsonFactory is! JsonFactory<T>) {
      /// throw serializer not found error;
      return null;
    }

    return jsonFactory(values);
  }

  List<T> _decodeList<T>(List values) {
    return values.where((v) => v != null).map<T>((v) => _decode<T>(v)).toList();
  }

  dynamic _decode<T>(entity) {
    if (entity is Map) return _decodeMap<T>(entity.cast());

    if (entity is Iterable) return _decodeList<T>(entity.toList());

    return entity;
  }

  @override
  FutureOr<Response<ResultType>> convertResponse<ResultType, Item>(Response response) async {
    final jsonRes = await super.convertResponse(response);

    return jsonRes.copyWith<ResultType>(body: _decode<Item>(jsonRes.body['data']));
  }


  @override
  Request convertRequest(Request request) {
    var req = super.convertRequest(request);

    if ( [HttpMethod.Post, HttpMethod.Patch, HttpMethod.Put].contains(req.method) ) {
      var body = jsonDecode(req.body);

      body['channel'] = ENV.channel;
      // body['device'] = ENV.device;
      body['version'] = Prefs.getString(Prefs.version);

      req = req.copyWith(
        body: jsonEncode(body)
      );
    }

    return req;
  }
}
