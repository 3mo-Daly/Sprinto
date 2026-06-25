import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprinto/core/theme/app_theme.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';

void main() {
  Widget harness(ViewStatus status) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: AsyncStateView(
        status: status,
        errorMessage: 'Could not load',
        onRetry: () {},
        loadingBuilder: (_) => const Text('LOADING'),
        successBuilder: (_) => const Text('SUCCESS'),
        emptyBuilder: (_) => const Text('EMPTY'),
      ),
    ),
  );

  testWidgets('renders the loading frame', (tester) async {
    await tester.pumpWidget(harness(ViewStatus.loading));
    expect(find.text('LOADING'), findsOneWidget);
    expect(find.text('SUCCESS'), findsNothing);
  });

  testWidgets('renders the success frame', (tester) async {
    await tester.pumpWidget(harness(ViewStatus.success));
    expect(find.text('SUCCESS'), findsOneWidget);
  });

  testWidgets('renders the empty frame', (tester) async {
    await tester.pumpWidget(harness(ViewStatus.empty));
    expect(find.text('EMPTY'), findsOneWidget);
  });

  testWidgets('renders the error frame with the message', (tester) async {
    await tester.pumpWidget(harness(ViewStatus.failure));
    expect(find.text('Could not load'), findsOneWidget);
    expect(find.text('LOADING'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
  });
}
