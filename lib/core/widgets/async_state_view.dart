import 'package:flutter/material.dart';
import 'package:sprinto/core/widgets/error_view.dart';

/// The four resolved states a data-backed screen can be in.
///
/// `empty` is distinct from `success`: it is emitted only when a load succeeds
/// with zero rows, so an empty list is never rendered as a blank success.
enum ViewStatus { loading, success, empty, failure }

/// Routes a [ViewStatus] to exactly one of four frames.
///
/// This is the only place a screen branches on load state. Builders are used so
/// the inactive branches are never constructed. The `failure` branch renders the
/// shared [ErrorView] with the message the Cubit carries and the screen's own
/// retry callback.
class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    required this.status,
    required this.onRetry,
    required this.loadingBuilder,
    required this.successBuilder,
    required this.emptyBuilder,
    this.errorMessage,
    super.key,
  });

  final ViewStatus status;
  final VoidCallback onRetry;
  final WidgetBuilder loadingBuilder;
  final WidgetBuilder successBuilder;
  final WidgetBuilder emptyBuilder;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      ViewStatus.loading => loadingBuilder(context),
      ViewStatus.success => successBuilder(context),
      ViewStatus.empty => emptyBuilder(context),
      ViewStatus.failure => ErrorView(
        message: errorMessage ?? 'Something went wrong. Please try again.',
        onRetry: onRetry,
      ),
    };
  }
}
