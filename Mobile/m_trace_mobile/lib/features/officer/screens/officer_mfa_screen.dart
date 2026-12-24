import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class OfficerMfaScreen extends ConsumerStatefulWidget {
  const OfficerMfaScreen({super.key});

  @override
  ConsumerState<OfficerMfaScreen> createState() => _OfficerMfaScreenState();
}

class _OfficerMfaScreenState extends ConsumerState<OfficerMfaScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter any 6 digits to simulate MFA verification.'),
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) {
      return;
    }

    ref.read(officerProvider.notifier).completeMfaVerification();
    setState(() => _isVerifying = false);
    context.go(AppRoutes.officerDashboard);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).activeUser;

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Officer MFA Verification'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: TextButton.icon(
              onPressed: () async {
                await ref.read(sessionProvider.notifier).clearSession();
                if (context.mounted) {
                  context.go(AppRoutes.roleSelection);
                }
              },
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text(AppStrings.switchRole),
            ),
          ),
        ],
      ),
      maxWidth: 540,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Simulated Multi-Factor Verification',
            message:
                'This screen demonstrates an MFA step for the MACRA Officer workspace only. It does not perform real authentication or provide security.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryRedSoft,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.primaryRedBorder),
                      ),
                      child: const Icon(
                        Icons.security_outlined,
                        color: AppColors.primaryRed,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verify Regulatory Session',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            user?.fullName ?? 'Kondwani Chirwa',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Enter any 6-digit demonstration code to proceed to the regulatory oversight dashboard.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: '6-Digit MFA Code (Simulated)',
                  hintText: 'e.g. 482910',
                  controller: _codeController,
                  prefixIcon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    ActionChip(
                      label: const Text('Fill Demo Code (482910)'),
                      onPressed: () => _codeController.text = '482910',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Verify and Open Dashboard',
                  icon: Icons.verified_user_outlined,
                  isLoading: _isVerifying,
                  onPressed: _verify,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
