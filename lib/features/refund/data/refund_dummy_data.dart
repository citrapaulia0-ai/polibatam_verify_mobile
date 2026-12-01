import '../domain/models/refund_application.dart';

abstract final class RefundDummyData {
  static List<RefundApplication> createList() => [
    fajar(),
    RefundApplication(
      name: 'Gita Ramadhani',
      registrationNumber: 'RF-2026-002',
      program: 'Cyber Security',
      category: RefundCategory.perubahanJadwal,
      submittedAt: '21 Nov 2026 · 10:15',
      amountPaid: 200000,
      formFee: 50000,
      refundAmount: 150000,
      bankName: 'Bank Mandiri',
      accountNumber: '•••• 4201',
      accountHolder: 'Gita Ramadhani',
      initialStatus: RefundStatus.diproses,
      initialActivities: const [
        RefundActivity(
          description: 'Pengajuan refund dibuat',
          timestamp: '21 Nov 2026 · 10:15',
        ),
        RefundActivity(
          description: 'Status pengajuan berubah menjadi Diproses',
          timestamp: '21 Nov 2026 · 11:00',
        ),
      ],
    ),
    RefundApplication(
      name: 'Hana Putri',
      registrationNumber: 'RF-2026-003',
      program: 'Web Development',
      category: RefundCategory.alasanPribadi,
      submittedAt: '22 Nov 2026 · 08:40',
      amountPaid: 200000,
      formFee: 50000,
      refundAmount: 150000,
      bankName: 'Bank BRI',
      accountNumber: '•••• 1183',
      accountHolder: 'Hana Putri',
      initialStatus: RefundStatus.danaDikembalikan,
      initialActivities: const [
        RefundActivity(
          description: 'Pengajuan refund dibuat',
          timestamp: '22 Nov 2026 · 08:40',
        ),
        RefundActivity(
          description: 'Status pengajuan berubah menjadi Diproses',
          timestamp: '22 Nov 2026 · 09:10',
        ),
        RefundActivity(
          description: 'Bukti transfer refund diunggah (bukti_transfer.pdf)',
          timestamp: '22 Nov 2026 · 09:30',
        ),
        RefundActivity(
          description: 'Status berubah menjadi Dana Dikembalikan',
          timestamp: '22 Nov 2026 · 09:45',
        ),
      ],
      evidenceName: 'bukti_transfer.pdf',
      evidenceSize: 248000,
      isPreviewEvidence: true,
    ),
  ];

  static RefundApplication fajar({
    RefundStatus status = RefundStatus.diajukan,
    bool includePreviewEvidence = false,
  }) {
    final hasPreviewEvidence =
        includePreviewEvidence || status == RefundStatus.danaDikembalikan;
    const submitted = '20 Nov 2026 · 09:00';
    const processed = '20 Nov 2026 · 10:00';
    const uploaded = '20 Nov 2026 · 10:30';
    const returned = '20 Nov 2026 · 10:45';
    final activities = <RefundActivity>[
      const RefundActivity(
        description: 'Pengajuan refund dibuat',
        timestamp: submitted,
      ),
    ];

    if (status != RefundStatus.diajukan) {
      activities.add(
        const RefundActivity(
          description: 'Status pengajuan berubah menjadi Diproses',
          timestamp: processed,
        ),
      );
    }
    if (hasPreviewEvidence) {
      activities.add(
        const RefundActivity(
          description: 'Bukti transfer refund diunggah (bukti_transfer.pdf)',
          timestamp: uploaded,
        ),
      );
    }
    if (status == RefundStatus.danaDikembalikan) {
      activities.add(
        const RefundActivity(
          description: 'Status berubah menjadi Dana Dikembalikan',
          timestamp: returned,
        ),
      );
    }

    return RefundApplication(
      name: 'Fajar Nugroho',
      registrationNumber: 'RF-2026-001',
      program: 'Data Science',
      category: RefundCategory.kuotaTidakTerpenuhi,
      submittedAt: submitted,
      amountPaid: 250000,
      formFee: 50000,
      refundAmount: 200000,
      bankName: 'Bank BNI',
      accountNumber: '•••• 8210',
      accountHolder: 'Fajar Nugroho',
      initialStatus: status,
      initialActivities: activities,
      evidenceName: hasPreviewEvidence ? 'bukti_transfer.pdf' : null,
      evidenceSize: hasPreviewEvidence ? 248000 : null,
      isPreviewEvidence: hasPreviewEvidence,
    );
  }
}
