import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/simulated_qr_code.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ScanQrScreen extends ConsumerStatefulWidget {
  const ScanQrScreen({super.key});

  @override
  ConsumerState<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends ConsumerState<ScanQrScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  String? _lastError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _processCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    final parcel = ref.read(fieldAgentProvider).findByTrackingCode(code);
    ref.read(fieldAgentProvider.notifier).recordScan(
          code,
          found: parcel != null,
        );

    if (parcel == null) {
      setState(() {
        _lastError = 'No parcel matched code $code in local mock data.';
      });
      return;
    }

    setState(() => _lastError = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Simulated scan matched ${parcel.trackingCode}.')),
    );
    context.push(AppRoutes.fieldAgentParcelDetail(parcel.trackingCode));
  }

  void _submitManual() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    _processCode(_codeController.text);
  }

  @override
  Widget build(BuildContext context) {
    final parcels = ref.watch(fieldAgentProvider).parcels;

    return AppScaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      maxWidth: 680,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Simulated QR Scanner',
            message:
                'Camera access is simulated for browser demonstration. Tap a sample label below or enter a tracking code manually.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 220,
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: AppColors.accentYellow,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.qr_code_scanner,
                        size: 72,
                        color: AppColors.accentYellow,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Align parcel QR label inside frame',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.white,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Simulated Viewfinder',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.accentYellow,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Manual Tracking Code Lookup',
                        hintText: 'MW-LLW24019',
                        controller: _codeController,
                        prefixIcon: Icons.qr_code,
                        validator: Validators.trackingCode,
                      ),
                      if (_lastError != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _lastError!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.error,
                              ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Lookup Tracking Code',
                        icon: Icons.search,
                        onPressed: _submitManual,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(
            title: 'Quick Sample Scans',
            subtitle: 'Select any parcel below to simulate scanning its QR label.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: parcels.take(3).map((parcel) {
              return InkWell(
                onTap: () => _processCode(parcel.trackingCode),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: SimulatedQrCode(data: parcel.trackingCode, size: 112),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
