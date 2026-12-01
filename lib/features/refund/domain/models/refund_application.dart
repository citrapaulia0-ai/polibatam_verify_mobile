import 'package:flutter/foundation.dart';

enum RefundStatus {
  diajukan('Diajukan'),
  diproses('Diproses'),
  danaDikembalikan('Dana Dikembalikan');

  const RefundStatus(this.label);

  final String label;
}

enum RefundCategory {
  kuotaTidakTerpenuhi('Pembatalan Program (Kuota Tidak Terpenuhi)'),
  perubahanJadwal('Pembatalan Program (Perubahan Jadwal)'),
  alasanPribadi('Pembatalan Program (Alasan Pribadi)');

  const RefundCategory(this.label);

  final String label;
}

class RefundActivity {
  const RefundActivity({required this.description, required this.timestamp});

  final String description;
  final String timestamp;
}

class RefundApplication extends ChangeNotifier {
  RefundApplication({
    required this.name,
    required this.registrationNumber,
    required this.program,
    required this.category,
    required this.submittedAt,
    required this.amountPaid,
    required this.formFee,
    required this.refundAmount,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
    required RefundStatus initialStatus,
    required List<RefundActivity> initialActivities,
    String? evidencePath,
    String? evidenceName,
    int? evidenceSize,
    this.isPreviewEvidence = false,
  }) : _status = initialStatus,
       _activities = List.of(initialActivities),
       // Preserve public parameter names while keeping mutable state private.
       // ignore: prefer_initializing_formals
       _evidencePath = evidencePath,
       // ignore: prefer_initializing_formals
       _evidenceName = evidenceName,
       // ignore: prefer_initializing_formals
       _evidenceSize = evidenceSize;

  final String name;
  final String registrationNumber;
  final String program;
  final RefundCategory category;
  final String submittedAt;
  final int amountPaid;
  final int formFee;
  final int refundAmount;
  final String bankName;
  final String accountNumber;
  final String accountHolder;

  RefundStatus _status;
  final List<RefundActivity> _activities;
  String? _evidencePath;
  String? _evidenceName;
  int? _evidenceSize;
  final bool isPreviewEvidence;

  RefundStatus get status => _status;
  List<RefundActivity> get activities => List.unmodifiable(_activities);
  String? get evidencePath => _evidencePath;
  String? get evidenceName => _evidenceName;
  int? get evidenceSize => _evidenceSize;
  bool get hasEvidence => _evidencePath != null || isPreviewEvidence;

  bool startProcessing() {
    if (_status != RefundStatus.diajukan) return false;

    _status = RefundStatus.diproses;
    _activities.add(
      RefundActivity(
        description: 'Status pengajuan berubah menjadi Diproses',
        timestamp: _currentTimestamp(),
      ),
    );
    notifyListeners();
    return true;
  }

  bool attachEvidence({
    required String path,
    required String name,
    required int size,
  }) {
    if (_status != RefundStatus.diproses ||
        path.isEmpty ||
        name.isEmpty ||
        isPreviewEvidence) {
      return false;
    }

    _evidencePath = path;
    _evidenceName = name;
    _evidenceSize = size;
    _activities.add(
      RefundActivity(
        description: 'Bukti transfer refund diunggah ($name)',
        timestamp: _currentTimestamp(),
      ),
    );
    notifyListeners();
    return true;
  }

  bool markAsRefunded() {
    if (_status != RefundStatus.diproses || !hasEvidence) return false;

    _status = RefundStatus.danaDikembalikan;
    _activities.add(
      RefundActivity(
        description: 'Status berubah menjadi Dana Dikembalikan',
        timestamp: _currentTimestamp(),
      ),
    );
    notifyListeners();
    return true;
  }

  static String _currentTimestamp() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${months[now.month - 1]} ${now.year} · $hour:$minute';
  }
}

String formatRupiah(int amount) {
  final digits = amount.toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp$formatted';
}
