import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/field_agent/models/malawi_locations.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/offline_status_banner.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class UpdateStatusScreen extends ConsumerStatefulWidget {
  const UpdateStatusScreen({
    super.key,
    this.initialTrackingCode,
  });

  final String? initialTrackingCode;

  @override
  ConsumerState<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends ConsumerState<UpdateStatusScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedCode;
  ParcelStatus _newStatus = ParcelStatus.inTransit;
  String _location = MalawiLocations.hubs[1];
  bool _isSaving = false;
  Parcel? _updatedParcel;

  @override
  void initState() {
    super.initState();
    final parcels = ref.read(fieldAgentProvider).parcels;
    if (widget.initialTrackingCode != null &&
        parcels.any(
          (p) =>
              p.trackingCode.toUpperCase() ==
              widget.initialTrackingCode!.trim().toUpperCase(),
        )) {
      _selectedCode = widget.initialTrackingCode!.trim().toUpperCase();
    } else if (parcels.isNotEmpty) {
      _selectedCode = parcels.first.trackingCode;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedCode == null || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final isOffline = ref.read(fieldAgentProvider).isOffline;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Status Update'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Parcel: $_selectedCode'),
              const SizedBox(height: AppSpacing.xs),
              Text('New Status: ${_newStatus.label}'),
              const SizedBox(height: AppSpacing.xs),
              Text('Location: $_location'),
              if (isOffline) ...[
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(
                  label: 'Offline update will queue for sync',
                  tone: StatusBadgeTone.warning,
                  icon: Icons.cloud_off_outlined,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 44),
              ),
              child: const Text('Apply Update'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isSaving = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) {
      return;
    }

    final agentName =
        ref.read(sessionProvider).activeUser?.fullName ?? 'Chisomo Banda';
    final updated = ref.read(fieldAgentProvider.notifier).updateParcelStatus(
          trackingCode: _selectedCode!,
          newStatus: _newStatus,
          location: _location,
          agentName: agentName,
          notes: _notesController.text,
        );

    setState(() {
      _isSaving = false;
      _updatedParcel = updated;
    });

    if (updated != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.isPendingSync
                ? 'Status update for ${updated.trackingCode} queued offline.'
                : '${updated.trackingCode} updated to ${updated.status.label}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final agentState = ref.watch(fieldAgentProvider);
    final selectedParcel = _selectedCode == null
        ? null
        : agentState.findByTrackingCode(_selectedCode!);

    if (_updatedParcel != null) {
      final parcel = _updatedParcel!;
      return AppScaffold(
        appBar: AppBar(title: const Text('Status Updated')),
        maxWidth: 620,
        body: Column(
          children: [
            SuccessStateView(
              title: 'Status Updated',
              message:
                  '${parcel.trackingCode} is now marked as ${parcel.status.label}.',
            ),
            AppButton(
              label: 'View Parcel Details',
              icon: Icons.visibility_outlined,
              onPressed: () => context.push(
                AppRoutes.fieldAgentParcelDetail(parcel.trackingCode),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Update Another Parcel',
              variant: AppButtonVariant.secondary,
              onPressed: () {
                _notesController.clear();
                setState(() => _updatedParcel = null);
              },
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
      appBar: AppBar(title: const Text('Update Parcel Status')),
      maxWidth: 700,
      body: agentState.parcels.isEmpty
          ? EmptyStateView(
              title: 'No parcels available',
              message: 'Register a parcel before recording a status update.',
              actionLabel: 'Register Parcel',
              onAction: () => context.push(AppRoutes.fieldAgentRegister),
            )
          : Form(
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
                        Text(
                          'Select Parcel',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCode,
                          isExpanded: true,
                          items: agentState.parcels
                              .map(
                                (parcel) => DropdownMenuItem<String>(
                                  value: parcel.trackingCode,
                                  child: Text(
                                    '${parcel.trackingCode} - ${parcel.destination}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedCode = value);
                          },
                        ),
                        if (selectedParcel != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Text(
                                'Current status: ',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              ParcelStatusBadge(
                                status: selectedParcel.status,
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'New Status',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DropdownButtonFormField<ParcelStatus>(
                          initialValue: _newStatus,
                          isExpanded: true,
                          items: ParcelStatus.values
                              .map(
                                (status) => DropdownMenuItem<ParcelStatus>(
                                  value: status,
                                  child: Text(status.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _newStatus = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Checkpoint / Hub Location',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DropdownButtonFormField<String>(
                          initialValue: _location,
                          isExpanded: true,
                          items: MalawiLocations.hubs
                              .map(
                                (hub) => DropdownMenuItem<String>(
                                  value: hub,
                                  child: Text(hub),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _location = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Handover / Inspection Notes',
                          hintText: 'Add seal condition or checkpoint remarks',
                          controller: _notesController,
                          maxLines: 3,
                          validator: (value) => Validators.minLength(
                            value,
                            length: 4,
                            label: 'Notes',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: agentState.isOffline
                        ? 'Queue Status Update Offline'
                        : 'Save Status Update',
                    icon: Icons.check_circle_outline,
                    isLoading: _isSaving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
    );
  }
}
