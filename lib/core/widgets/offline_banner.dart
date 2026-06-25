import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// Wraps the app and shows a subtle "Offline — showing saved data" strip at the
/// top whenever data is being served from the cache.
///
/// Lives above the router so it is global and the feature screens need no
/// changes. When the strip is shown it occupies the top inset, so the content's
/// top padding is removed to avoid a double gap.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    required this.isOffline,
    required this.child,
    super.key,
  });

  final ValueListenable<bool> isOffline;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isOffline,
      builder: (context, offline, _) => Column(
        children: <Widget>[
          if (offline) const _OfflineBar(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: offline,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.statusPending.withValues(alpha: 0.16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x4,
            vertical: 6,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.cloud_off_rounded,
                size: 14,
                color: AppColors.statusPending,
              ),
              const SizedBox(width: 6),
              Text(
                'Offline — showing saved data',
                style: context.text.bodySmall?.copyWith(
                  color: AppColors.statusPending,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
