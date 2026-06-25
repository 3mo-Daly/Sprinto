import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// Presents [child] in the shared glass bottom sheet.
///
/// One wrapper for every sheet in the app, so they all inherit the same fixes:
/// `useRootNavigator: true` renders the sheet above the floating bottom nav, and
/// `isScrollControlled` + a keyboard-inset pad + a scrollable body keep the
/// action button visible above the keyboard instead of overflowing.
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _GlassSheet(child: child),
  );
}

class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Padding(
      // Lift the whole sheet above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.sheetRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: glass.blurSigma,
            sigmaY: glass.blurSigma,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: glass.surfaceStrong,
              borderRadius: AppRadius.sheetRadius,
              border: Border.all(color: glass.border),
            ),
            child: SafeArea(
              top: false,
              // Scrollable body: when the keyboard shrinks the available space,
              // the content scrolls instead of overflowing.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x5,
                  AppSpacing.x3,
                  AppSpacing.x5,
                  AppSpacing.x5,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.colors.outline,
                          borderRadius: AppRadius.pillRadius,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x5),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
