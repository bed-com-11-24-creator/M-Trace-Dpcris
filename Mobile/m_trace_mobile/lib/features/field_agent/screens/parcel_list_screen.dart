import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/parcel_list_tile.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

enum _ParcelFilter {
  all,
  pendingSync,
  registered,
  inTransit,
  atHub,
  outForDelivery,
  delivered,
  delayed,
  flagged;

  String get label {
    switch (this) {
      case _ParcelFilter.all:
        return 'All';
      case _ParcelFilter.pendingSync:
        return 'Pending Sync';
      case _ParcelFilter.registered:
        return 'Registered';
      case _ParcelFilter.inTransit:
        return 'In Transit';
      case _ParcelFilter.atHub:
        return 'At Hub';
      case _ParcelFilter.outForDelivery:
        return 'Out for Delivery';
      case _ParcelFilter.delivered:
        return 'Delivered';
      case _ParcelFilter.delayed:
        return 'Delayed';
      case _ParcelFilter.flagged:
        return 'Flagged';
    }
  }
}

class ParcelListScreen extends ConsumerStatefulWidget {
  const ParcelListScreen({super.key});

  @override
  ConsumerState<ParcelListScreen> createState() => _ParcelListScreenState();
}

class _ParcelListScreenState extends ConsumerState<ParcelListScreen> {
  final _searchController = TextEditingController();
  _ParcelFilter _selectedFilter = _ParcelFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Parcel> _applyFilters(List<Parcel> parcels) {
    final normalized = _query.trim().toLowerCase();
    return parcels.where((parcel) {
      final matchesFilter = switch (_selectedFilter) {
        _ParcelFilter.all => true,
        _ParcelFilter.pendingSync => parcel.isPendingSync,
        _ParcelFilter.registered => parcel.status == ParcelStatus.registered,
        _ParcelFilter.inTransit => parcel.status == ParcelStatus.inTransit,
        _ParcelFilter.atHub => parcel.status == ParcelStatus.atHub,
        _ParcelFilter.outForDelivery =>
          parcel.status == ParcelStatus.outForDelivery,
        _ParcelFilter.delivered => parcel.status == ParcelStatus.delivered,
        _ParcelFilter.delayed => parcel.status == ParcelStatus.delayed,
        _ParcelFilter.flagged => parcel.status == ParcelStatus.flagged,
      };
      if (!matchesFilter) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return parcel.trackingCode.toLowerCase().contains(normalized) ||
          parcel.senderName.toLowerCase().contains(normalized) ||
          parcel.recipientName.toLowerCase().contains(normalized) ||
          parcel.origin.toLowerCase().contains(normalized) ||
          parcel.destination.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final agentState = ref.watch(fieldAgentProvider);
    final filtered = _applyFilters(agentState.parcels);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('My Parcels'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: IconButton(
              tooltip: 'Register Parcel',
              onPressed: () => context.push(AppRoutes.fieldAgentRegister),
              icon: const Icon(Icons.add_box_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Search Parcels',
            hintText: 'Tracking code, sender, recipient, or city',
            controller: _searchController,
            prefixIcon: Icons.search,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _ParcelFilter.values.map((filter) {
                final selected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: Text(filter.label),
                    selected: selected,
                    checkmarkColor: AppColors.primaryRed,
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${filtered.length} parcel${filtered.length == 1 ? '' : 's'} found',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (filtered.isEmpty)
            AppCard(
              child: EmptyStateView(
                title: 'No matching parcels',
                message:
                    'Try adjusting your search query or register a new parcel.',
                actionLabel: 'Reset Filters',
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                    _selectedFilter = _ParcelFilter.all;
                  });
                },
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  ParcelListTile(
                    parcel: filtered[i],
                    onTap: () => context.push(
                      AppRoutes.fieldAgentParcelDetail(
                        filtered[i].trackingCode,
                      ),
                    ),
                  ),
                  if (i < filtered.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
