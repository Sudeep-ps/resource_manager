import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/app_router.dart';
import '../../widgets/section_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resources = ref.watch(resourceListProvider).resources;
    final projects = ref.watch(projectListProvider).projects;
    final allocations = ref.watch(allocationNotifierProvider).allocations;

    final availableCount = resources.where((r) => r.available).length;
    final assignedCount = resources.where((r) => !r.available).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Resource Manager')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back',
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 6),
              Text(
                'Monitor resource availability, projects and allocations in one place.',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              // Stats row
              Row(
                children: [
                  _StatCard(
                    title: 'Resources',
                    value: '${resources.length}',
                    caption: '$availableCount available',
                    icon: Icons.storage,
                    color: Colors.green.shade700,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    title: 'Projects',
                    value: '${projects.length}',
                    caption: 'Active plans',
                    icon: Icons.folder_shared,
                    color: Colors.teal.shade700,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    title: 'Allocations',
                    value: '${allocations.length}',
                    caption: 'Active now',
                    icon: Icons.link,
                    color: Colors.blueGrey.shade700,
                  ),
                ],
              ),
              const SectionHeader(title: 'Quick access'),
              Row(
                children: [
                  _ActionCard(
                    icon: Icons.storage,
                    label: 'Resources',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoute.resources),
                  ),
                  const SizedBox(width: 12),
                  _ActionCard(
                    icon: Icons.folder_shared,
                    label: 'Projects',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoute.projects),
                  ),
                  const SizedBox(width: 12),
                  _ActionCard(
                    icon: Icons.link,
                    label: 'Allocations',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoute.allocation),
                  ),
                ],
              ),
              const SectionHeader(title: 'Latest updates'),
              _UpdateTile(
                icon: Icons.rocket_launch_outlined,
                title: 'New project launched',
                subtitle: 'Mobile CRM Launch is ready for requirements review.',
              ),
              _UpdateTile(
                icon: Icons.laptop_mac,
                title: 'Resource assigned',
                subtitle: 'MacBook Pro was allocated to Mobile CRM Launch.',
              ),
              _UpdateTile(
                icon: Icons.meeting_room_outlined,
                title: 'Space booked',
                subtitle: 'Training Room reserved for Q4 workshops.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 12),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(caption,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey.shade500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding:
              const EdgeInsets.symmetric(vertical: 18.0, horizontal: 8.0),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile(
      {required this.icon,
      required this.title,
      required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withOpacity(0.12),
          child: Icon(icon,
              size: 20, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
