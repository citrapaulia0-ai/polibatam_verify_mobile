// HM-04
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../widgets/auth_brand_header.dart';

/// L5 · Verifikasi 2FA — input kode OTP 6 digit dari aplikasi autentikator.
class TwoFactorScreen extends StatefulWidget {
  const TwoFactorScreen({
    super.key,
    this.initialCode = '',
    this.onVerify,
    this.isLoading = false,
  });

  final String initialCode;
  final ValueChanged<String>? onVerify;
  final bool isLoading;

  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleVerify() {
    final code = _codeController.text.trim();
    if (widget.onVerify != null) {
      widget.onVerify!(code);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          code.length == 6
              ? 'Kode verifikasi dikirim.'
              : 'Masukkan 6 digit kode verifikasi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space24,
              vertical: AppSpacing.space24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.contentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthBrandHeader(
                    tagline:
                        'Masukkan kode 6 digit dari aplikasi autentikator. Kode berganti setiap 30 detik; 5 kali salah, sesi login dibatalkan.',
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  const Text(
                    'Kode verifikasi (6 digit)',
                    style: AppTextStyles.label,
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTextStyles.body.copyWith(
                      letterSpacing: 3,
                      color: AppColors.textPrimary,
                    ),
                    onSubmitted: (_) => _handleVerify(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '••• •••',
                      hintStyle: AppTextStyles.bodyMuted.copyWith(
                        letterSpacing: 3,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space16,
                        vertical: AppSpacing.space12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusControl,
                        ),
                        borderSide: const BorderSide(
                          color: AppColors.divider,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusControl,
                        ),
                        borderSide: const BorderSide(
                          color: AppColors.accentCyan,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  PvButton(
                    label: 'Verifikasi',
                    variant: PvButtonVariant.primary,
                    size: PvButtonSize.large,
                    isFullWidth: true,
                    isLoading: widget.isLoading,
                    onPressed: _handleVerify,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
