import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polibatam_verify_mobile/features/refund/data/refund_dummy_data.dart';
import 'package:polibatam_verify_mobile/features/refund/domain/models/refund_application.dart';
import 'package:polibatam_verify_mobile/features/refund/presentation/screens/refund_detail_screen.dart';
import 'package:polibatam_verify_mobile/features/refund/presentation/screens/refund_list_screen.dart';
import 'package:polibatam_verify_mobile/main.dart';

void main() {
  testWidgets('RF1 search and status/category filters work together', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: RefundListScreen(applications: RefundDummyData.createList()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'RF-2026-002');
    await tester.pumpAndSettle();
    expect(find.text('Gita Ramadhani'), findsWidgets);
    expect(find.text('Fajar Nugroho'), findsNothing);
    expect(find.text('Hana Putri'), findsNothing);

    await tester.tap(find.text('Status: Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diproses').last);
    await tester.pumpAndSettle();
    expect(find.text('Gita Ramadhani'), findsWidgets);

    await tester.tap(find.text('Kategori: Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perubahan Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Gita Ramadhani'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'nama-tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('Fajar Nugroho'), findsNothing);
    expect(find.text('Gita Ramadhani'), findsNothing);
    expect(find.text('Hana Putri'), findsNothing);
  });

  testWidgets(
    'RF2 through RF6 state updates require evidence and confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final application = RefundDummyData.fajar();
      await tester.pumpWidget(
        MaterialApp(home: RefundListScreen(applications: [application])),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fajar Nugroho'));
      await tester.pumpAndSettle();
      expect(find.byType(RefundDetailScreen), findsOneWidget);
      expect(find.text('Rp200.000'), findsWidgets);

      await tester.tap(find.text('Proses Refund'));
      await tester.pumpAndSettle();
      expect(find.text('Proses Refund?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(application.status, RefundStatus.diajukan);

      await tester.tap(find.text('Proses Refund'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi'));
      await tester.pumpAndSettle();
      expect(application.status, RefundStatus.diproses);
      await tester.scrollUntilVisible(
        find.text('Riwayat Refund'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Status pengajuan berubah menjadi Diproses'),
        findsOneWidget,
      );

      final returnedButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Tandai Dana Dikembalikan'),
      );
      expect(returnedButton.onPressed, isNull);

      expect(
        application.attachEvidence(
          path: r'C:\refund\bukti-transfer.pdf',
          name: 'bukti-transfer.pdf',
          size: 248000,
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('bukti-transfer.pdf'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('bukti-transfer.pdf'), findsOneWidget);

      await tester.tap(find.text('Tandai Dana Dikembalikan'));
      await tester.pumpAndSettle();
      expect(find.text('Tandai Dana Dikembalikan?'), findsOneWidget);
      await tester.tap(find.text('Konfirmasi'));
      await tester.pumpAndSettle();
      expect(application.status, RefundStatus.danaDikembalikan);
      expect(
        application.activities.map((activity) => activity.description),
        containsAll([
          'Pengajuan refund dibuat',
          'Status pengajuan berubah menjadi Diproses',
          'Bukti transfer refund diunggah (bukti-transfer.pdf)',
          'Status berubah menjadi Dana Dikembalikan',
        ]),
      );
      await tester.scrollUntilVisible(
        find.text('Refund selesai'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Refund selesai', skipOffstage: false), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, 'Tandai Dana Dikembalikan'),
        findsNothing,
      );
      expect(application.startProcessing(), isFalse);
      expect(application.markAsRefunded(), isFalse);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Dana Dikembalikan'), findsOneWidget);
    },
  );

  testWidgets('RF3 preview launcher item opens the confirmation dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final item = find.text('RF3 · Konfirmasi Proses Refund');
    await tester.scrollUntilVisible(
      item,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(item);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.textContaining('Fajar Nugroho diubah menjadi Diproses'),
      findsOneWidget,
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('Preview Launcher opens RF1, RF2, RF4, RF5 and RF6', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    for (final preview in [
      'RF1 · Daftar Pengajuan Refund',
      'RF2 · Detail Pengajuan Refund',
      'RF4 · Refund Diproses',
      'RF5 · Bukti Transfer Terunggah',
      'RF6 · Dana Dikembalikan',
    ]) {
      final item = find.text(preview);
      await tester.scrollUntilVisible(
        item,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(
        find.text(
          preview.startsWith('RF1') ? 'Pengajuan Refund' : 'Detail Refund',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
    }
  });

  test('RF6 preview fixture has one consistent completed refund record', () {
    final application = RefundDummyData.fajar(
      status: RefundStatus.danaDikembalikan,
      includePreviewEvidence: true,
    );

    expect(application.name, 'Fajar Nugroho');
    expect(application.refundAmount, 200000);
    expect(application.status, RefundStatus.danaDikembalikan);
    expect(application.hasEvidence, isTrue);
    expect(application.activities, hasLength(4));

    final completedWithoutExplicitEvidence = RefundDummyData.fajar(
      status: RefundStatus.danaDikembalikan,
    );
    expect(completedWithoutExplicitEvidence.hasEvidence, isTrue);
  });
}
