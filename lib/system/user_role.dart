import 'package:flutter/foundation.dart';

/// Peran petugas verifikasi yang aktif pada sesi aplikasi.
enum UserRole {
  adminKeuangan(
    nama: 'Budi Santoso',
    jabatan: 'Admin Keuangan',
    email: 'budi@polibatam.ac.id',
  ),
  adminBerkas(
    nama: 'Rina Lestari',
    jabatan: 'Admin Berkas',
    email: 'rina@polibatam.ac.id',
  );

  const UserRole({
    required this.nama,
    required this.jabatan,
    required this.email,
  });

  final String nama;
  final String jabatan;
  final String email;
}

/// Role dummy sederhana untuk menentukan tampilan tab Pendaftaran dan profil.
final ValueNotifier<UserRole> activeUserRole =
    ValueNotifier<UserRole>(UserRole.adminKeuangan);
