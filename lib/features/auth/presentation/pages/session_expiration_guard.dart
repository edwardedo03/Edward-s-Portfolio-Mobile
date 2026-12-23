import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/features/auth/presentation/providers/auth_provider.dart';

class SessionExpirationGuard extends ConsumerStatefulWidget {
  const SessionExpirationGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SessionExpirationGuard> createState() =>
      _SessionExpirationGuardState();
}

// ini widget nampilin dialog expiration
class _SessionExpirationGuardState extends ConsumerState<SessionExpirationGuard>
    with WidgetsBindingObserver {
  Timer? _warningTimer;
  Timer? _expiryTimer;
  bool _warningShown = false;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  Future<void> _schedule() async {
    final storage = ref.read(tokenStorageProvider);
    if (!await storage.isSessionValid()) {
      await _expire();
      return;
    }
    final expiresAt = await storage.readExpirationTime();
    if (!mounted || expiresAt == null) return;
    _warningTimer?.cancel();
    _expiryTimer?.cancel();
    final remaining = expiresAt.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      await _expire();
      return;
    }
    if (remaining <= const Duration(minutes: 1)) {
      _showWarning();
    } else {
      _warningTimer = Timer(
        remaining - const Duration(minutes: 1),
        _showWarning,
      );
    }
    _expiryTimer = Timer(remaining, _expire);
  }

  void _showWarning() {
    if (!mounted || _warningShown) return;
    _warningShown = true;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Almost Expired'),
        content: const Text(
          'Your session will expire in 1 minute. Please save your changes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _expire() async {
    if (_loggingOut || !mounted) return;
    _loggingOut = true;
    _warningTimer?.cancel();
    _expiryTimer?.cancel();
    await ref.read(authControllerProvider.notifier).logout();
    if (!mounted) return;
    ref.invalidate(authSessionProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please log in again.'),
          ),
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _warningTimer?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
