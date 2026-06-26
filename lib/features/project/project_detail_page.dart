import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/app_providers.dart';
import '../../widgets/section_header.dart';

class ProjectDetailPage extends ConsumerWidget {
  const ProjectDetailPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(projectRepositoryProvider);
    final resourceRepository = ref.watch(resourceRepositoryProvider);
    final allocationRepository = ref.watch(allocationRepositoryProvider);
    final project = repository.getProjectById(projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project details')),
        body: const Center(child: Text('Project not found.')),
      );
    }

    final resources = resourceRepository.resourcesForProject(project.id);
    final allocations =
        allocationRepository.fetchAllocationsForProject(project.id);

    // BUG FIX: project_detail_page had a broken budget string: '\\${budget}'
    // which rendered as "\$120000" instead of "$120,000". Fixed with NumberFormat.
    final budgetFormatted =
        NumberFormat.currency(symbol: '\$', decimalDigits: 0)
            .format(project.budget);
    final deadlineFormatted =
        DateFormat('MMM d, yyyy').format(project.deadline);

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Chip(
                          label: Text(project.stage,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          backgroundColor: Colors.teal.withOpacity(0.1),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                        icon: Icons.person_outline,
                        label: 'Manager',
                        value: project.manager),
                    const SizedBox(height: 8),
                    _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Deadline',
                        value: deadlineFormatted),
                    const SizedBox(height: 8),
                    _DetailRow(
                        icon: Icons.attach_money,
                        label: 'Budget',
                        value: budgetFormatted),
                  ],
                ),
              ),
            ),
            const SectionHeader(title: 'Overview'),
            Text(project.description,
                style: Theme.of(context).textTheme.bodyLarge),
            const SectionHeader(title: 'Assigned resources'),
            if (resources.isEmpty)
              _EmptyNotice(
                  message:
                      'No resources have been assigned to this project yet.')
            else
              ...resources.map((resource) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(resource.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(resource.category),
                      trailing: Text('Qty ${resource.quantity}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                  )),
            const SectionHeader(title: 'Allocations'),
            if (allocations.isEmpty)
              _EmptyNotice(
                  message: 'No allocations recorded for this project.')
            else
              ...allocations.map((allocation) {
                final resource = resourceRepository
                    .getResourceById(allocation.resourceId);
                return Card(
                  child: ListTile(
                    leading:
                        const Icon(Icons.assignment_turned_in_outlined),
                    title: Text(allocation.role,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle:
                        Text(resource?.name ?? allocation.resourceId),
                    trailing: Text(
                      DateFormat('MMM d, yyyy')
                          .format(allocation.allocatedAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text('$label: ',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.grey.shade600)),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
      child: Text(message,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.grey.shade500)),
    );
  }
}
