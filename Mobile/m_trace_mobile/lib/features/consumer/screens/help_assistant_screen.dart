import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class HelpAssistantScreen extends ConsumerStatefulWidget {
  const HelpAssistantScreen({super.key});

  @override
  ConsumerState<HelpAssistantScreen> createState() =>
      _HelpAssistantScreenState();
}

class _HelpAssistantScreenState extends ConsumerState<HelpAssistantScreen> {
  final _messageController = TextEditingController();

  static const List<String> _quickPrompts = [
    'How do I track a parcel?',
    'Why verify my identity?',
    'How do I file a complaint?',
    'How to report an unlicensed courier?',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = preset ?? _messageController.text;
    if (text.trim().isEmpty) {
      return;
    }
    ref.read(consumerProvider.notifier).sendHelpMessage(text);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(consumerProvider).helpMessages;

    return AppScaffold(
      appBar: AppBar(title: const Text('Digital Help Assistant')),
      maxWidth: 740,
      scrollable: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Simulated Help Assistant',
            message:
                'Responses are generated locally from predefined FAQ logic and do not connect to a live AI service.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: _quickPrompts
                .map(
                  (prompt) => ActionChip(
                    label: Text(prompt),
                    onPressed: () => _send(prompt),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListView.separated(
                itemCount: messages.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return Align(
                    alignment: message.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: message.isUser
                              ? AppColors.primaryRed
                              : AppColors.surfaceVariant,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Text(
                          message.text,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: message.isUser
                                    ? AppColors.white
                                    : AppColors.textPrimary,
                              ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Ask about tracking, complaints, or verification',
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _send,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(56, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Icon(Icons.send),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
