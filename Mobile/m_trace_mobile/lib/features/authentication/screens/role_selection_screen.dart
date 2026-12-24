import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/authentication/widgets/role_option_card.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole? _pendingRole;

  Future<void> _openRole(UserRole role) async {
    setState(() {
      _pendingRole = role;
    });

    final success = await ref.read(sessionProvider.notifier).selectRole(role);
    if (!mounted) {
      return;
    }

    setState(() {
      _pendingRole = null;
    });

    if (!success) {
      final errorMessage = ref.read(sessionProvider).errorMessage ??
          'Could not initialize simulated session.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
      return;
    }

    switch (role) {
      case UserRole.fieldAgent:
        context.go(AppRoutes.fieldAgent);
      case UserRole.consumer:
        context.go(AppRoutes.consumer);
      case UserRole.officer:
        context.go(AppRoutes.officer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final isWide = !Responsive.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    final roleCards = [
      RoleOptionCard(
        role: UserRole.fieldAgent,
        title: AppStrings.fieldAgentTitle,
        description: AppStrings.fieldAgentSubtitle,
        icon: Icons.qr_code_scanner,
        moduleCountLabel: '8 interactive screens',
        isSelected: session.activeUser?.role == UserRole.fieldAgent,
        isLoading: session.isLoading && _pendingRole == UserRole.fieldAgent,
        onTap: () => _openRole(UserRole.fieldAgent),
      ),
      RoleOptionCard(
        role: UserRole.consumer,
        title: AppStrings.consumerTitle,
        description: AppStrings.consumerSubtitle,
        icon: Icons.inventory_2_outlined,
        moduleCountLabel: '10 interactive screens',
        isSelected: session.activeUser?.role == UserRole.consumer,
        isLoading: session.isLoading && _pendingRole == UserRole.consumer,
        onTap: () => _openRole(UserRole.consumer),
      ),
      RoleOptionCard(
        role: UserRole.officer,
        title: AppStrings.officerTitle,
        description: AppStrings.officerSubtitle,
        icon: Icons.shield_outlined,
        moduleCountLabel: '6 interactive screens',
        isSelected: session.activeUser?.role == UserRole.officer,
        isLoading: session.isLoading && _pendingRole == UserRole.officer,
        onTap: () => _openRole(UserRole.officer),
      ),
    ];

    return AppScaffold(
      appBar: AppBar(
        title: const BrandMark(size: 36, showSubtitle: true),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: StatusBadge(
                label: 'Prototype',
                tone: StatusBadgeTone.warning,
                icon: Icons.science_outlined,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoleHeroBanner(
            title: AppConstants.appFullName,
            subtitle:
                'Unified digital parcel tracking, field operations, consumer protection, and regulatory oversight frontend built for the ${AppConstants.challengeName}.',
            badgeLabel: AppConstants.challengeName,
          ),
          const SizedBox(height: AppSpacing.lg),
          const PrototypeBanner(),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(
            title: AppStrings.roleSelectionTitle,
            subtitle: AppStrings.roleSelectionSubtitle,
          ),
          const SizedBox(height: AppSpacing.md),
          if (isWide)
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 880 ? 3 : 2;
                const spacing = AppSpacing.md;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: roleCards
                      .map(
                        (card) => SizedBox(
                          width: cardWidth,
                          child: card,
                        ),
                      )
                      .toList(),
                );
              },
            )
          else
            Column(
              children: [
                for (var i = 0; i < roleCards.length; i++) ...[
                  roleCards[i],
                  if (i < roleCards.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              'M-TRACE Frontend Foundation v0.1.0 | Malawi',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
