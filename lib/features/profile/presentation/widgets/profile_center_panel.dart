// lib/features/profile/presentation/widgets/profile_center_panel.dart

import 'package:flutter/material.dart';
import '../../domain/entities/profile.dart';
import 'profile_info_section.dart';

/// Center panel used in wide and very-wide layouts.
/// Contains the 3-tab view: Edit Info / Activity / Subscription.
/// Activity and Subscription tabs are stubbed — migrated in future slices.
class ProfileCenterPanel extends StatefulWidget {
  final Profile profile;
  final bool showHeader;

  const ProfileCenterPanel({
    super.key,
    required this.profile,
    this.showHeader = true,
  });

  @override
  State<ProfileCenterPanel> createState() => _ProfileCenterPanelState();
}

class _ProfileCenterPanelState extends State<ProfileCenterPanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        if (widget.showHeader) ...[
          Container(
            padding: const EdgeInsets.all(16),
            color: cs.surfaceContainerLow,
            child: Row(
              children: [
                Icon(Icons.person, color: cs.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Profile',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
        TabBar(
          controller: _tabController,
          labelColor: cs.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(icon: Icon(Icons.edit, size: 20), text: 'Edit Info'),
            Tab(
                icon: Icon(Icons.local_fire_department, size: 20),
                text: 'Activity'),
            Tab(
                icon: Icon(Icons.card_membership, size: 20),
                text: 'Subscription'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              ProfileInfoSection(profile: widget.profile),
              _ActivityPlaceholder(),
              _SubscriptionPlaceholder(),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department, size: 48, color: cs.primary),
          const SizedBox(height: 16),
          const Text('Activity heatmap — coming in activity migration slice'),
        ],
      ),
    );
  }
}

class _SubscriptionPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.card_membership, size: 48, color: cs.primary),
          const SizedBox(height: 16),
          const Text(
              'Subscription plans — coming in subscription migration slice'),
        ],
      ),
    );
  }
}