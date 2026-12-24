import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/core/utils/validators.dart';
import 'package:m_trace_mobile/features/consumer/models/consumer_models.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/mock_data/mock_consumer_data.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({
    super.key,
    this.initialTrackingCode,
  });

  final String? initialTrackingCode;

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trackingController = TextEditingController();
  final _descriptionController = TextEditingController();

  ComplaintCategory _category = ComplaintCategory.delayedDelivery;
  String? _selectedEvidence;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTrackingCode != null) {
      _trackingController.text = widget.initialTrackingCode!.toUpperCase();
    }
  }

  @override
  void dispose() {
    _trackingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectSimulatedImage() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Simulated Evidence Image',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Prototype mode uses local sample attachment names instead of uploading real files.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final sample in sampleEvidenceOptions)
                  ListTile(
                    leading: const Icon(
                      Icons.image_outlined,
                      color: AppColors.primaryRed,
                    ),
                    title: Text(sample),
                    onTap: () => Navigator.of(sheetContext).pop(sample),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null) {
      setState(() => _selectedEvidence = chosen);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final trackingInput = _trackingController.text.trim();
    if (trackingInput.isNotEmpty) {
      final trackingError = Validators.trackingCode(trackingInput);
      if (trackingError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(trackingError)),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) {
      return;
    }

    final complaint = ref.read(consumerProvider.notifier).submitComplaint(
          category: _category,
          description: _descriptionController.text,
          trackingCode: trackingInput.isEmpty ? null : trackingInput,
          evidenceFileName: _selectedEvidence,
        );

    _descriptionController.clear();
    _trackingController.clear();
    setState(() {
      _isSubmitting = false;
      _selectedEvidence = null;
      _category = ComplaintCategory.delayedDelivery;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Complaint ${complaint.referenceCode} submitted (simulated).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complaints = ref.watch(consumerProvider).complaints;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(title: const Text('Complaints')),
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
                    title: 'Submit a Complaint',
                    subtitle: 'Report delivery issues for simulated regulatory review.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Category', style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<ComplaintCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    items: ComplaintCategory.values
                        .map(
                          (item) => DropdownMenuItem<ComplaintCategory>(
                            value: item,
                            child: Text(item.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Tracking Code (Optional)',
                    hintText: 'MW-LLW24019',
                    controller: _trackingController,
                    prefixIcon: Icons.qr_code,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Issue Description',
                    hintText: 'Describe what happened, date, and courier details',
                    controller: _descriptionController,
                    maxLines: 4,
                    validator: (value) => Validators.minLength(
                      value,
                      length: 10,
                      label: 'Description',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Evidence Image (Optional, Simulated)',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (_selectedEvidence != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRedSoft,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.primaryRedBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.image_outlined,
                            color: AppColors.primaryRed,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              _selectedEvidence!,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.primaryRedDark,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove image',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () =>
                                setState(() => _selectedEvidence = null),
                          ),
                        ],
                      ),
                    )
                  else
                    AppButton(
                      label: 'Attach Evidence Image',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.add_photo_alternate_outlined,
                      onPressed: _selectSimulatedImage,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Submit Complaint',
                    icon: Icons.send_outlined,
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(
            title: 'Complaint History',
            subtitle: 'Track previously submitted simulated complaints.',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (complaints.isEmpty)
            const AppCard(
              child: EmptyStateView(
                title: 'No complaints logged',
                message: 'Submitted complaints will appear here.',
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < complaints.length; i++) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                complaints[i].referenceCode,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.primaryRed,
                                ),
                              ),
                            ),
                            StatusBadge(
                              label: complaints[i].status.label,
                              tone: complaints[i].status ==
                                      ComplaintStatus.resolved
                                  ? StatusBadgeTone.success
                                  : complaints[i].status ==
                                          ComplaintStatus.underReview
                                      ? StatusBadgeTone.warning
                                      : StatusBadgeTone.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          complaints[i].category.label,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          complaints[i].description,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          [
                            Formatters.formatDateTime(complaints[i].createdAt),
                            if (complaints[i].trackingCode != null)
                              'Parcel ${complaints[i].trackingCode}',
                            if (complaints[i].evidenceFileName != null)
                              'Attachment: ${complaints[i].evidenceFileName}',
                          ].join(' | '),
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (i < complaints.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
