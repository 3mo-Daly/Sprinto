import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/theme_extensions.dart';
import 'package:sprinto/core/widgets/status_pill.dart';

void main() {
  Future<void> pumpPill(
    WidgetTester tester,
    StatusSwatch swatch,
    String label,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusPill(label: label, swatch: swatch),
        ),
      ),
    );
  }

  testWidgets('colors the label with the done swatch', (tester) async {
    await pumpPill(tester, AppStatusColors.light.done, 'Done');
    final text = tester.widget<Text>(find.text('Done'));
    expect(text.style?.color, AppColors.statusDone);
  });

  testWidgets('colors the label with the pending swatch', (tester) async {
    await pumpPill(tester, AppStatusColors.light.pending, 'To do');
    final text = tester.widget<Text>(find.text('To do'));
    expect(text.style?.color, AppColors.statusPending);
  });
}
