import 'dart:async';

/// Networking-originated auth signals.
enum AuthEvent {
  /// Token refresh failed unrecoverably; the session can no longer continue.
  sessionExpired,
}

/// A tiny broadcast bus that lets the network layer notify the app that the
/// session ended, without importing the auth feature.
///
/// The token-refresh interceptor emits [AuthEvent.sessionExpired] on an
/// unrecoverable 401; the global `AuthCubit` listens and flips to
/// `unauthenticated`. This is the only networking-triggered logout in the app.
class AuthEventBus {
  final StreamController<AuthEvent> _controller =
      StreamController<AuthEvent>.broadcast();

  /// Events emitted by the network layer.
  Stream<AuthEvent> get stream => _controller.stream;

  /// Signals that the session has expired and the user must re-authenticate.
  void emitSessionExpired() {
    if (_controller.isClosed) return;
    _controller.add(AuthEvent.sessionExpired);
  }

  /// Releases the underlying controller.
  Future<void> dispose() => _controller.close();
}
