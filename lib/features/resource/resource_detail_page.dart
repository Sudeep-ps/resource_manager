import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../widgets/section_header.dart';

class ResourceDetailPage extends ConsumerWidget {
  const ResourceDetailPage({super.key, required this.resourceId});

  final String resourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(resourceRepositoryProvider);
    final allocationRepo = ref.watch(allocationRepositoryProvider);
    final resource = repository.getResourceById(resourceId);

    if (resource == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resource details')),
        body: const Center(child: Text('Resource not found.')),
      );
    }

    final projectName = ref
        .watch(projectRepositoryProvider)
        .getProjectById(resource.assignedProjectId ?? '')
        ?.name;
    final allocations = allocationRepo.fetchAllocationsForResource(resource.id);
    final statusColor =
        resource.available ? Colors.green.shade700 : Colors.orange.shade700;

    return Scaffold(
      appBar: AppBar(title: Text(resource.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BUG FIX: category was shown with textTheme.titleMedium but had no
            // visual separation from the name in AppBar. Added a proper header card.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resource.category,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: statusColor)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _DetailChip(label: resource.status, color: statusColor),
                      const SizedBox(width: 10),
                      _DetailChip(
                          label: 'Qty ${resource.quantity}',
                          color: Colors.blueGrey.shade600),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeader(title: 'Location'),
            _InfoRow(icon: Icons.location_on_outlined, text: resource.location),
            if (projectName != null) ...[
              const SectionHeader(title: 'Assigned project'),
              _InfoRow(icon: Icons.folder_shared_outlined, text: projectName),
            ],
            const SectionHeader(title: 'Overview'),
            Text(resource.description,
                style: Theme.of(context).textTheme.bodyLarge),
            const SectionHeader(title: 'Allocation history'),
            if (allocations.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'No allocation history for this resource yet.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey.shade500),
                ),
              )
            else
              ...allocations.map((allocation) {
                final project = ref
                    .watch(projectRepositoryProvider)
                    .getProjectById(allocation.projectId);
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_turned_in_outlined),
                    title: Text(allocation.role,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(project?.name ?? allocation.projectId),
                    trailing: Text(
                      _formatDate(allocation.allocatedAt),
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

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      backgroundColor: color.withOpacity(0.12),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child:
              Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
