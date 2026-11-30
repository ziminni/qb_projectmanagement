import 'package:buildpro_frontend/core/di/service_locator.dart';
import 'package:buildpro_frontend/data/repositories/procurement_repository.dart';
import 'package:buildpro_frontend/features/reports/viewmodels/reports_viewmodel.dart';
import 'package:buildpro_frontend/features/reports/views/reports_page.dart';
import 'package:buildpro_frontend/routes/routes.dart';
import 'package:buildpro_frontend/shared/pdf/pdf_renderer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUp(resetServices);

  for (final size in const [Size(412, 915), Size(1400, 1000)]) {
    testWidgets(
      'project manager reports dashboard renders cleanly at ${size.width.toInt()}px',
      (tester) async {
        await pumpApp(tester, size: size);
        await signInAs(tester, 'ramon@example.ph');
        await goTo(tester, AppRoutes.reports);

        expect(tester.takeException(), isNull);
        expect(find.text('Physical accomplishment'), findsOneWidget);

        final scrollable = find
            .descendant(
              of: find.byType(ReportsPage),
              matching: find.byType(Scrollable),
            )
            .first;

        for (final (pairIndex, leftTitle, rightTitle) in const [
          (1, 'Planned vs. Actual S-Curve', 'DUPA Budget vs. Actual Spend'),
          (
            2,
            'Billing, Cashflow & Variation Orders',
            'Materials & Procurement Audit',
          ),
          (3, 'Site Operations & Manpower', 'Site Issues & Verification Queue'),
        ]) {
          await tester.scrollUntilVisible(
            find.text(leftTitle),
            300,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: leftTitle);

          if (size.width >= 1000) {
            final leftSize = tester.getSize(
              find.byKey(ValueKey('report-pair-$pairIndex-left')),
            );
            final rightSize = tester.getSize(
              find.byKey(ValueKey('report-pair-$pairIndex-right')),
            );
            expect(
              leftSize.height,
              equals(rightSize.height),
              reason: 'Pair $pairIndex containers must match height',
            );
          } else {
            await tester.scrollUntilVisible(
              find.text(rightTitle),
              300,
              scrollable: scrollable,
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: rightTitle);
          }
        }
      },
    );
  }

  testWidgets('period switching, API-like fallback, and PDF export work', (
    tester,
  ) async {
    getIt.unregister<ProcurementRepository>();
    getIt.registerLazySingleton<ProcurementRepository>(ApiLikeProcurement.new);

    await pumpApp(tester);
    await signInAs(tester, 'ramon@example.ph');
    await goTo(tester, AppRoutes.reports);
    expect(tester.takeException(), isNull);

    // Even when cost feed is unavailable, Pair 1 containers still match height.
    final leftH = tester
        .getSize(find.byKey(const ValueKey('report-pair-1-left')))
        .height;
    final rightH = tester
        .getSize(find.byKey(const ValueKey('report-pair-1-right')))
        .height;
    expect(leftH, equals(rightH));

    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final vm = ReportsViewModel(
      session: getIt(),
      projects: getIt(),
      clients: getIt(),
      schedule: getIt(),
      billing: getIt(),
      procurement: getIt(),
      dailyReports: getIt(),
      labor: getIt(),
      costService: getIt(),
    );
    await vm.load();
    final pdfBytes = await PdfRenderer.render(
      vm.buildPdfReport(),
      company: 'Queen Builders',
    );
    expect(pdfBytes, isNotEmpty);
  });
}
