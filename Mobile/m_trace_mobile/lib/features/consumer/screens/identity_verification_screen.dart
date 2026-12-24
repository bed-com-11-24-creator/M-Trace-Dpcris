import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class IdentityVerificationScreen extends ConsumerStatefulWidget {
  const IdentityVerificationScreen({
    super.key,
    this.nextTrackingCode,
  });

  final String? nextTrackingCode;

  @override
  ConsumerState<IdentityVerificationScreen> createState() =>
      _IdentityVerificationScreenState();
}

class _IdentityVerificationScreenState
    extends ConsumerState<IdentityVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpRequested = false;
  bool _isVerifying = false;

  @override
  void dispose() {
    _idController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _requestOtp() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _otpRequested = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulated OTP sent. Enter any 6 digits (e.g. 240190).'),
      ),
    );
  }

  Future<void> _verify() async {
    if (_otpController.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a 6-digit simulated OTP code.')),
      );
      return;
    }

    setState(() => _isVerifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) {
      return;
    }

    ref.read(consumerProvider.notifier).completeIdentityVerification();
    setState(() => _isVerifying = false);

    final nextCode = widget.nextTrackingCode;
    if (nextCode != null && nextCode.isNotEmpty) {
      context.go(AppRoutes.consumerParcelDetail(nextCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = ref.watch(consumerProvider).isIdentityVerified;

    return AppScaffold(
      appBar: AppBar(title: const Text('Identity Verification')),
      maxWidth: 560,
      body: isVerified
          ? Column(
              children: [
                const SuccessStateView(
                  title: 'Identity Verified (Simulated)',
                  message:
                      'Private parcel details such as contact numbers, declared values, and handover notes are now unlocked for this session.',
                ),
                AppButton(
                  label: 'Go to My Parcels',
                  icon: Icons.inventory_2_outlined,
                  onPressed: () => context.go(AppRoutes.consumerParcels),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Lock Private Details Again',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.lock_outline,
                  onPressed: () => ref
                      .read(consumerProvider.notifier)
                      .resetIdentityVerification(),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PrototypeBanner(
                  title: 'Simulated Verification Gate',
                  message:
                      'Do not enter real National ID numbers or sensitive data. Use fictional sample values to test unlocking private parcel details.',
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryRedSoft,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                              child: const Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.primaryRed,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Confirm Ownership',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Sample National ID Reference',
                          hintText: 'e.g. MW-DEMO-1234',
                          controller: _idController,
                          prefixIcon: Icons.badge_outlined,
                          validator: (value) => Validators.minLength(
                            value,
                            length: 6,
                            label: 'ID reference',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Registered Malawi Phone',
                          hintText: '+265 882 000 204',
                          controller: _phoneController,
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: Validators.malawiPhone,
                        ),
                        if (_otpRequested) ...[
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: 'Simulated 6-Digit OTP',
                            hintText: 'Enter any 6 digits (e.g. 240190)',
                            controller: _otpController,
                            prefixIcon: Icons.pin_outlined,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: _otpRequested
                              ? 'Verify and Unlock Details'
                              : 'Send Simulated OTP',
                          icon: _otpRequested
                              ? Icons.check_circle_outline
                              : Icons.sms_outlined,
                          isLoading: _isVerifying,
                          onPressed: _otpRequested ? _verify : _requestOtp,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
