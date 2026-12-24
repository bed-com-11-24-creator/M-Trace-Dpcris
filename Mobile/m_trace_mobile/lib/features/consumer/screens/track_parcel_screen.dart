import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/features/consumer/widgets/consumer_tracking_timeline.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class TrackParcelScreen extends ConsumerStatefulWidget {
  const TrackParcelScreen({
    super.key,
    this.initialCode,
  });

  final String? initialCode;

  @override
  ConsumerState<TrackParcelScreen> createState() => _TrackParcelScreenState();
}

class _TrackParcelScreenState extends ConsumerState<TrackParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  Parcel? _matchedParcel;
  String? _notFoundCode;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCode?.trim().toUpperCase();
    if (initial != null && initial.isNotEmpty) {
      _codeController.text = initial;
      _matchedParcel = ref.read(consumerProvider).findParcel(initial);
    } else {
      _codeController.text = 'MW-LLW24019';
      _matchedParcel = ref.read(consumerProvider).findParcel('MW-LLW24019');
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _lookup([String? presetCode]) async {
    if (presetCode != null) {
      _codeController.text = presetCode;
    } else if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final code = _codeController.text.trim().toUpperCase();
    setState(() {
      _isSearching = true;
      _notFoundCode = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) {
      return;
    }

    final found = ref.read(consumerProvider).findParcel(code);
    setState(() {
      _isSearching = false;
      _matchedParcel = found;
      _notFoundCode = found == null ? code : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consumerProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(title: const Text('Track Parcel')),
      maxWidth: 780,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Enter Tracking Code',
                    subtitle: 'View live simulated status from registration to delivery.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Tracking Code',
                    hintText: 'MW-LLW24019',
                    controller: _codeController,
                    prefixIcon: Icons.qr_code,
                    validator: Validators.trackingCode,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: state.parcels
                        .map(
                          (parcel) => ActionChip(
                            label: Text(parcel.trackingCode),
                            onPressed: () => _lookup(parcel.trackingCode),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Track Shipment',
                    icon: Icons.search,
                    isLoading: _isSearching,
                    onPressed: _lookup,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_isSearching)
            const LoadingStateView(message: 'Searching simulated ledger...')
          else if (_notFoundCode != null)
            AppCard(
              child: ErrorStateView(
                title: 'Tracking code not found',
                message:
                    'No simulated parcel matched $_notFoundCode. Try selecting one of the sample chips above.',
              ),
            )
          else if (_matchedParcel != null) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _matchedParcel!.trackingCode,
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppColors.primaryRed,
                          ),
                        ),
                      ),
                      ParcelStatusBadge(status: _matchedParcel!.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${_matchedParcel!.origin} to ${_matchedParcel!.destination}',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${_matchedParcel!.courierName} | Estimated Delivery: ${Formatters.formatDate(_matchedParcel!.estimatedDelivery)}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: state.isIdentityVerified
                        ? 'View Full Private Parcel Details'
                        : 'Verify Identity for Private Details',
                    variant: AppButtonVariant.secondary,
                    icon: state.isIdentityVerified
                        ? Icons.visibility_outlined
                        : Icons.lock_outline,
                    onPressed: () {
                      final code = _matchedParcel!.trackingCode;
                      if (state.isIdentityVerified) {
                        context.push(AppRoutes.consumerParcelDetail(code));
                      } else {
                        context.push('${AppRoutes.consumerVerify}?next=$code');
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Shipment Progress Timeline',
                    subtitle:
                        'Registration, collection, transit, hub arrival, and final delivery.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConsumerTrackingTimeline(parcel: _matchedParcel!),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
