import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/verifikasi_berkas.dart';

void main() {
  testWidgets('Alur penolakan dokumen T1 -> T2 -> T3 -> T4 berjalan lengkap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyV1),
      ),
    );

    // Pastikan data awal V1 tampil.
    expect(find.text('Andi Pratama'), findsWidgets);
    expect(
      find.text('No. Pendaftaran PV-2026-000101 · Rekayasa Perangkat Lunak'),
      findsOneWidget,
    );
    expect(find.text('Diajukan'), findsOneWidget);

    // Buka dokumen SKHU dan tandai Valid.
    await tester.tap(find.text('SKHU / DAFTAR NILAI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valid'));
    await tester.pumpAndSettle();

    // Buka dokumen KTP dan pilih Tolak untuk memicu bottom sheet T1.
    await tester.tap(find.text('KARTU TANDA PENDUDUK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();

    // T1: Bottom sheet Tolak Dokumen · KTP tampil.
    expect(find.text('Tolak Dokumen · KTP'), findsOneWidget);
    expect(find.text('Alasan (kriteria KTP) *'), findsOneWidget);
    expect(find.text('Scan buram / tidak terbaca'), findsOneWidget);
    expect(find.text('Bukan dokumen KTP'), findsOneWidget);
    expect(find.text('NIK/nama tidak sesuai formulir'), findsOneWidget);

    // T2: Tekan Tolak Dokumen tanpa memilih alasan -> muncul banner error.
    await tester.tap(find.text('Tolak Dokumen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pilih minimal satu alasan dari kriteria'),
      findsOneWidget,
    );

    // Pilih satu alasan -> banner error hilang.
    await tester.tap(find.text('Scan buram / tidak terbaca'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pilih minimal satu alasan dari kriteria'),
      findsNothing,
    );

    // Kirim penolakan dokumen KTP.
    await tester.tap(find.text('Tolak Dokumen'));
    await tester.pumpAndSettle();

    // Tekan Selesaikan verifikasi -> buka dialog konfirmasi tolak T3.
    await tester.ensureVisible(find.text('Selesaikan verifikasi'));
    await tester.tap(find.text('Selesaikan verifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Selesaikan Verifikasi'), findsOneWidget);
    expect(
      find.text(
        'Hasil: KTP Ditolak · Ijazah Valid · SKHU Valid → status berkas Perlu Revisi. Peserta diminta mengunggah ulang KTP.',
      ),
      findsOneWidget,
    );

    // Tekan Selesaikan -> masuk ke status T4.
    await tester.tap(find.text('Selesaikan'));
    await tester.pumpAndSettle();

    expect(find.text('Perlu Revisi'), findsOneWidget);
    expect(find.text('Belum ditempatkan'), findsOneWidget);
    expect(find.text('Berkas Perlu Revisi'), findsOneWidget);
    expect(find.text('Rina Lestari · 18 Nov 2026 10:42'), findsOneWidget);
    expect(
      find.text('Berkas Perlu Revisi · KTP ditolak: Scan buram / tidak terbaca'),
      findsOneWidget,
    );
    expect(find.text('Keputusan tersimpan'), findsOneWidget);
    expect(find.text('Selesaikan verifikasi'), findsNothing);
  });
}
