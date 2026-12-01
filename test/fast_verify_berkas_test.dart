import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/features/fast_verify_berkas/fast_verify_berkas.dart';
import 'package:polibatam_verify_mobile/features/penampil_berkas/penampil_berkas.dart';

void main() {
  testWidgets(
    'FV1–FV11: Petunjuk, geser Valid/Tolak, penampil dokumen, ringkasan, urungkan, dan selesai',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const FastVerifyScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // FV1: Dialog petunjuk tampil otomatis saat pertama masuk.
      expect(find.text('Cara Memakai Fast Verify'), findsOneWidget);
      expect(find.text('Geser kanan'), findsOneWidget);
      expect(find.text('Geser kiri'), findsOneWidget);
      expect(find.text('Ketuk dokumen'), findsOneWidget);
      expect(find.text('Urungkan'), findsOneWidget);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();

      // FV2: Kartu pertama (Andi Pratama, 1 dari 24 menunggu).
      expect(find.text('1 dari 24 menunggu'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsWidgets);
      expect(
        find.text('Dokumen 1 dari 3 · ketuk untuk memperbesar'),
        findsOneWidget,
      );

      // Ketuk thumbnail untuk membuka PenampilBerkasScreen.
      await tester.tap(find.text('KARTU TANDA PENDUDUK'));
      await tester.pumpAndSettle();
      expect(find.byType(PenampilBerkasScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();

      // FV3: Geser kanan untuk menandai KTP Valid, lalu tombol Valid untuk Ijazah & SKHU.
      await tester.drag(
        find.byType(PendaftarSwipeCard),
        const Offset(250, 0),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Dokumen 2 dari 3 · ketuk untuk memperbesar'),
        findsOneWidget,
      );

      await tester.tap(find.text('Valid'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dokumen 3 dari 3 · ketuk untuk memperbesar'),
        findsOneWidget,
      );

      await tester.tap(find.text('Valid'));
      await tester.pumpAndSettle();

      // FV10: Dialog ringkasan Valid muncul.
      expect(find.text('Ringkasan pendaftar'), findsOneWidget);
      expect(
        find.text(
          'KTP Valid · Ijazah Valid · SKHU Valid → berkas Valid. Selesaikan dan lanjut ke pendaftar berikutnya?',
        ),
        findsOneWidget,
      );

      // Tekan Batal kembali ke dokumen terakhir (dokumen 3).
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dokumen 3 dari 3 · ketuk untuk memperbesar'),
        findsOneWidget,
      );

      // Putuskan dokumen 3 sebagai Tolak via geser kiri (FV4 -> FV5 -> FV6).
      await tester.drag(
        find.byType(PendaftarSwipeCard),
        const Offset(-250, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tolak Dokumen · SKHU'), findsOneWidget);

      // FV6: Validasi kosong.
      await tester.tap(find.text('Tolak Dokumen'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pilih minimal satu alasan dari kriteria'),
        findsOneWidget,
      );

      // Pilih alasan dan kirim penolakan.
      await tester.tap(find.text('Scan buram / tidak terbaca'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tolak Dokumen'));
      await tester.pumpAndSettle();

      // FV11: Dialog ringkasan Perlu Revisi muncul.
      expect(
        find.text(
          'KTP Valid · Ijazah Valid · SKHU Ditolak → berkas Perlu Revisi. Selesaikan dan lanjut?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Selesaikan & lanjut'));
      await tester.pumpAndSettle();

      // FV8: Pindah ke pendaftar ke-2 (Bella Safitri) + snackbar merah + URUNGKAN.
      expect(find.text('2 dari 24 menunggu'), findsOneWidget);
      expect(find.text('Bella Safitri'), findsWidgets);
      expect(find.text('Andi Pratama: berkas Perlu Revisi'), findsOneWidget);
      expect(find.text('URUNGKAN'), findsOneWidget);

      // Tekan URUNGKAN untuk kembali ke Andi Pratama.
      await tester.tap(find.text('URUNGKAN'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 24 menunggu'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsWidgets);

      // Ubah dokumen 3 jadi Valid dan lanjut -> FV7 snackbar biru tua.
      await tester.tap(find.text('Valid'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selesaikan & lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('2 dari 24 menunggu'), findsOneWidget);
      expect(find.text('Andi Pratama: 3/3 Valid · berkas Valid'), findsOneWidget);
      expect(find.text('URUNGKAN'), findsOneWidget);
    },
  );

  testWidgets('FV9: Menampilkan layar selesai setelah seluruh antrean selesai', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final queue = FastVerifyDummyData.buildAntrean().take(2).toList();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: FastVerifyScreen(
          initialQueue: queue,
          showGuideOnOpen: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pendaftar 1: 3x Valid.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Valid'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Selesaikan & lanjut'));
    await tester.pumpAndSettle();

    // Pendaftar 2: 2x Valid, 1x Tolak.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Valid'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Tolak dokumen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan buram / tidak terbaca'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tolak Dokumen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesaikan & lanjut'));
    await tester.pumpAndSettle();

    // FV9 tampil dengan ringkasan sesi.
    expect(find.byType(FastVerifySelesaiScreen), findsOneWidget);
    expect(
      find.text('Semua pendaftar menunggu sudah diperiksa'),
      findsOneWidget,
    );
    expect(find.text('Sesi ini: 1 Valid · 1 Perlu Revisi'), findsOneWidget);
    expect(find.text('Kembali ke Dashboard'), findsOneWidget);
    expect(find.text('Lihat Daftar Pendaftaran'), findsOneWidget);
  });
}
