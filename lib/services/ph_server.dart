import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class PhServer {
  static final PhServer _instance = PhServer._();
  factory PhServer() => _instance;
  PhServer._();

  HttpServer? _server;
  final _phController = StreamController<double>.broadcast();

  Stream<double> get phStream => _phController.stream;

  Future<void> start() async {
    if (kIsWeb || _server != null) return;
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
    _server!.listen(_handleRequest);
  }

  Future<void> _handleRequest(HttpRequest req) async {
    if (req.method == 'POST' && req.uri.path == '/api/ph') {
      try {
        final body = await utf8.decodeStream(req);
        final json = jsonDecode(body) as Map<String, dynamic>;
        final ph = (json['ph'] as num).toDouble();
        _phController.add(ph);
        req.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write('{"status":"ok"}');
      } catch (_) {
        req.response.statusCode = HttpStatus.badRequest;
      }
    } else {
      req.response.statusCode = HttpStatus.notFound;
    }
    await req.response.close();
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }
}
