import 'package:buildpro_frontend/features/auth/widgets/login_dialog.dart';
import 'package:buildpro_frontend/features/landing/views/landing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUp(resetServices);

  for (final size in const [
    Size(1440, 900),
    Size(1920, 1080),
    Size(412, 915),
  ]) {
    testWidgets('landing page lays out at ${size.width.toInt()}px', (
      tester,
    ) async {
      await pumpApp(tester, size: size);
      expect(tester.takeException(), isNull);
      expect(find.byType(LandingPage), findsOneWidget);
      expect(find.text('QUEEN BUILDERS'), findsWidgets);

      // Every section is on the page, down to the back cover.
      for (final text in [
        'team needs.',
        'who build.',
        'Common questions.',
        'Sign in to your workspace',
      ]) {
        await tester.scrollUntilVisible(
          find.textContaining(text),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: text);
      }
    });
  }

  testWidgets('a remark unfolds its answer', (tester) async {
    await pumpApp(tester, size: const Size(1440, 900));
    const question = 'Who can access the system?';
    await tester.scrollUntilVisible(
      find.text(question),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Access is limited'), findsNothing);
    await tester.tap(find.text(question));
    await tester.pumpAndSettle();
    expect(find.textContaining('Access is limited'), findsOneWidget);
  });

  testWidgets('the sign-in stamp opens the login dialog', (tester) async {
    await pumpApp(tester, size: const Size(1440, 900));
    await tester.tap(find.text('SIGN IN TO YOUR WORKSPACE'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginDialog), findsOneWidget);
  });
}
