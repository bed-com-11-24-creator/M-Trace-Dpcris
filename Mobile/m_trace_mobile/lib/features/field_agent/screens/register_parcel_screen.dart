import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/field_agent/models/malawi_locations.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/offline_status_banner.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/simulated_qr_code.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class RegisterParcelScreen extends ConsumerStatefulWidget {
  const RegisterParcelScreen({super.key});

  @override
  ConsumerState<RegisterParcelScreen> createState() =>
      _RegisterParcelScreenState();
}

class _RegisterParcelScreenState extends ConsumerState<RegisterParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderNameController = TextEditingController();
  final _senderPhoneController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _weightController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _origin = MalawiLocations.hubs[0];
  String _destination = MalawiLocations.hubs[3];
  ParcelServiceType _serviceType = ParcelServiceType.standard;
  bool _isSubmitting = false;
  Parcel? _createdParcel;

  @override
  void dispose() {
    _senderNameController.dispose();
    _senderPhoneController.dispose();
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _weightController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_origin == _destination) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Origin and destination must be different locations.'),
        ),
      );
      return;
    }

    final weightKg = double.parse(_weightController.text.trim());
    final estimatedFee = weightKg * _serviceType.ratePerKgMwk;
    final isOffline = ref.read(fieldAgentProvider).isOffline;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Parcel Registration'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isOffline) ...[
                  const StatusBadge(
                    label: 'Will queue offline for sync',
                    tone: StatusBadgeTone.warning,
                    icon: Icons.cloud_off_outlined,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _SummaryRow(
                  label: 'Sender',
                  value:
                      '${_senderNameController.text.trim()} (${_senderPhoneController.text.trim()})',
                ),
                _SummaryRow(
                  label: 'Recipient',
                  value:
                      '${_recipientNameController.text.trim()} (${_recipientPhoneController.text.trim()})',
                ),
                _SummaryRow(label: 'Origin', value: _origin),
                _SummaryRow(label: 'Destination', value: _destination),
                _SummaryRow(
                  label: 'Weight',
                  value: Formatters.formatWeightKg(weightKg),
                ),
                _SummaryRow(label: 'Service Type', value: _serviceType.label),
                _SummaryRow(
                  label: 'Est. Tariff',
                  value: Formatters.formatMwk(estimatedFee),
                ),
                _SummaryRow(
                  label: 'Description',
                  value: _descriptionController.text.trim(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Edit'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 44),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) {
      return;
    }

    final agentName =
        ref.read(sessionProvider).activeUser?.fullName ?? 'Chisomo Banda';
    final parcel = ref.read(fieldAgentProvider.notifier).registerParcel(
          NewParcelInput(
            senderName: _senderNameController.text,
            senderPhone: _senderPhoneController.text,
            recipientName: _recipientNameController.text,
            recipientPhone: _recipientPhoneController.text,
            origin: _origin,
            destination: _destination,
            weightKg: weightKg,
            description: _descriptionController.text,
            serviceType: _serviceType,
          ),
          agentName: agentName,
        );

    setState(() {
      _isSubmitting = false;
      _createdParcel = parcel;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          parcel.isPendingSync
              ? '${parcel.trackingCode} saved offline and added to Pending Sync.'
              : '${parcel.trackingCode} registered successfully (simulated).',
        ),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _senderNameController.clear();
    _senderPhoneController.clear();
    _recipientNameController.clear();
    _recipientPhoneController.clear();
    _weightController.clear();
    _descriptionController.clear();
    setState(() {
      _origin = MalawiLocations.hubs[0];
      _destination = MalawiLocations.hubs[3];
      _serviceType = ParcelServiceType.standard;
      _createdParcel = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final agentState = ref.watch(fieldAgentProvider);
    final isWide = !Responsive.isMobile(context);

    if (_createdParcel != null) {
      final parcel = _createdParcel!;
      return AppScaffold(
        appBar: AppBar(title: const Text('Parcel Registered')),
        maxWidth: 640,
        body: Column(
          children: [
            SuccessStateView(
              title: parcel.isPendingSync
                  ? 'Saved Offline for Sync'
                  : 'Parcel Registered',
              message: parcel.isPendingSync
                  ? 'Tracking code ${parcel.trackingCode} is queued locally and will clear when you run simulated synchronisation.'
                  : 'Tracking code ${parcel.trackingCode} has been recorded in local mock state.',
            ),
            SimulatedQrCode(data: parcel.trackingCode),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'View Parcel Details',
              icon: Icons.visibility_outlined,
              onPressed: () => context.push(
                AppRoutes.fieldAgentParcelDetail(parcel.trackingCode),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Register Another Parcel',
              variant: AppButtonVariant.secondary,
              icon: Icons.add,
              onPressed: _resetForm,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Back to Dashboard',
              variant: AppButtonVariant.text,
              onPressed: () => context.go(AppRoutes.fieldAgent),
            ),
          ],
        ),
      );
    }

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Register Parcel'),
      ),
      maxWidth: 780,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OfflineStatusBanner(
              isOffline: agentState.isOffline,
              pendingCount: agentState.pendingSyncParcels.length,
              onToggle: (offline) => ref
                  .read(fieldAgentProvider.notifier)
                  .toggleOfflineMode(offline),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Sender Details',
                    subtitle: 'Person or organisation dispatching the parcel.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFieldRow(
                    isWide: isWide,
                    first: AppTextField(
                      label: 'Sender Name',
                      hintText: 'e.g. Chifundo Mbewe',
                      controller: _senderNameController,
                      prefixIcon: Icons.person_outline,
                      validator: (value) =>
                          Validators.requiredField(value, label: 'Sender name'),
                    ),
                    second: AppTextField(
                      label: 'Sender Phone',
                      hintText: '+265 991 123 456',
                      controller: _senderPhoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.malawiPhone,
                    ),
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
                    title: 'Recipient Details',
                    subtitle: 'Person receiving the parcel at destination.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFieldRow(
                    isWide: isWide,
                    first: AppTextField(
                      label: 'Recipient Name',
                      hintText: 'e.g. Dalitso Kaunda',
                      controller: _recipientNameController,
                      prefixIcon: Icons.person_pin_outlined,
                      validator: (value) => Validators.requiredField(
                        value,
                        label: 'Recipient name',
                      ),
                    ),
                    second: AppTextField(
                      label: 'Recipient Phone',
                      hintText: '+265 882 654 321',
                      controller: _recipientPhoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.malawiPhone,
                    ),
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
                    title: 'Route and Parcel Specifications',
                    subtitle: 'Provide accurate route, weight, and service tier.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFieldRow(
                    isWide: isWide,
                    first: _LabeledDropdown<String>(
                      label: 'Origin',
                      value: _origin,
                      items: MalawiLocations.hubs,
                      itemLabel: (item) => item,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _origin = value);
                        }
                      },
                    ),
                    second: _LabeledDropdown<String>(
                      label: 'Destination',
                      value: _destination,
                      items: MalawiLocations.hubs,
                      itemLabel: (item) => item,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _destination = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFieldRow(
                    isWide: isWide,
                    first: AppTextField(
                      label: 'Weight (kg)',
                      hintText: 'e.g. 2.5',
                      controller: _weightController,
                      prefixIcon: Icons.scale_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.positiveWeight,
                    ),
                    second: _LabeledDropdown<ParcelServiceType>(
                      label: 'Service Type',
                      value: _serviceType,
                      items: ParcelServiceType.values,
                      itemLabel: (type) => type.label,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _serviceType = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Parcel Description',
                    hintText: 'Describe parcel contents and packaging condition',
                    controller: _descriptionController,
                    maxLines: 3,
                    validator: (value) => Validators.minLength(
                      value,
                      length: 6,
                      label: 'Parcel description',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: agentState.isOffline
                  ? 'Queue Parcel Offline'
                  : 'Review and Register Parcel',
              icon: Icons.check_circle_outline,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveFieldRow extends StatelessWidget {
  const _ResponsiveFieldRow({
    required this.isWide,
    required this.first,
    required this.second,
  });

  final bool isWide;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Column(
        children: [
          first,
          const SizedBox(height: AppSpacing.md),
          second,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: second),
      ],
    );
  }
}

class _LabeledDropdown<T> extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    itemLabel(item),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
