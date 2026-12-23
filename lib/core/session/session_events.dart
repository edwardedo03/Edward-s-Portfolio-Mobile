import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/core/storage/token_storage.dart';

final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents(ref.watch(tokenStorageProvider));
  ref.onDispose(events.dispose);
  return events;
});

final sessionInvalidationProvider = StreamProvider<void>((ref) {
  return ref.watch(sessionEventsProvider).invalidations;
});

class SessionEvents {
  SessionEvents(this._storage);

  final TokenStorage _storage;
  final _controller = StreamController<void>.broadcast();
  Future<void>? _invalidation;

  Stream<void> get invalidations => _controller.stream;

  Future<void> invalidateIfCurrent(String rejectedToken) {
    return _invalidation ??= _invalidate(rejectedToken).whenComplete(() {
      _invalidation = null;
    });
  }

  Future<void> _invalidate(String rejectedToken) async {
    final currentToken = await _storage.readAccessToken();
    if (currentToken != rejectedToken) return;
    await _storage.deleteSession();
    _controller.add(null);
  }

  void dispose() => _controller.close();
}
