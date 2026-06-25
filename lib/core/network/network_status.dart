import 'package:flutter/foundation.dart';

/// App-wide "are we serving stale data" signal.
///
/// Flipped by the repositories: a successful remote read marks online; falling
/// back to the cache on a `NetworkException` marks offline. The UI observes
/// [isOffline] to show a banner, so the feature Cubits/screens stay unaware of
/// where their data came from.
class NetworkStatus {
  final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);

  void markOffline() {
    if (!isOffline.value) isOffline.value = true;
  }

  void markOnline() {
    if (isOffline.value) isOffline.value = false;
  }

  void dispose() => isOffline.dispose();
}
