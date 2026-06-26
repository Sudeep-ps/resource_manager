import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../domain/entities/resource.dart';
import '../../domain/entities/project.dart';
import '../../widgets/section_header.dart';

class AllocationPage extends ConsumerStatefulWidget {
  const AllocationPage({super.key});

  @override
  ConsumerState<AllocationPage> createState() => _AllocationPageState();
}

class _AllocationPageState extends ConsumerState<AllocationPage> {
  String? _selectedResourceId;
  String? _selectedProjectId;
  final TextEditingController _roleController = TextEditingController();

  @override
  void dispose() {
    _roleController.dispose();
    super.dispose();
  }

  void _allocate() {
    final resourceId = _selectedResourceId;
    final projectId = _selectedProjectId;
    final role = _roleController.text.trim();

    if (resourceId == null || projectId == null || role.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a resource, project and enter a role.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ref
        .read(allocationNotifierProvider.notifier)
        .addAllocation(resourceId, projectId, role);

    // BUG FIX: after allocating, reset the dropdowns too so the form is
    // fully cleared and ready for next entry.
    setState(() {
      _selectedResourceId = null;
      _selectedProjectId = null;
    });
    _roleController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Allocation created successfully.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resources = ref.watch(resourceListProvider).resources;
    final projects = ref.watch(projectListProvider).projects;
    final allocations = ref.watch(allocationNotifierProvider).allocations;

    return Scaffold(
      appBar: AppBar(title: const Text('Allocations')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Form card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('New allocation',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  )),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedResourceId,
                        decoration:
                            const InputDecoration(labelText: 'Resource'),
                        items: resources.map((resource) {
                          return DropdownMenuItem(
                            value: resource.id,
                            child: Text('${resource.name} (${resource.category})'),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _selectedResourceId = value),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedProjectId,
                        decoration:
                            const InputDecoration(labelText: 'Project'),
                        items: projects.map((project) {
                          return DropdownMenuItem(
                            value: project.id,
                            child: Text(project.name),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _selectedProjectId = value),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _roleController,
                        decoration: const InputDecoration(
                          labelText: 'Role / assignment',
                          hintText: 'e.g. Development Laptop',
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _allocate,
                          icon: const Icon(Icons.link),
                          label: const Text('Allocate resource'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SectionHeader(title: 'Current allocations'),
              Expanded(
                child: allocations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.link_off,
                                size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text('No allocations yet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                        color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: allocations.length,
                        itemBuilder: (context, index) {
                          final allocation = allocations[index];
                          final resource = resources.firstWhere(
                            (r) => r.id == allocation.resourceId,
                            orElse: () => ResourceEntity(
                              id: allocation.resourceId,
                              name: allocation.resourceId,
                              category: 'Unknown',
                              status: 'Unknown',
                              available: false,
                              location: '',
                              quantity: 0,
                              description: '',
                            ),
                          );
                          final project = projects.firstWhere(
                            (p) => p.id == allocation.projectId,
                            orElse: () => ProjectEntity(
                              id: allocation.projectId,
                              name: allocation.projectId,
                              manager: 'Unknown',
                              deadline: DateTime.now(),
                              budget: 0,
                              stage: 'Unknown',
                              description: '',
                            ),
                          );

                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                  Icons.assignment_turned_in_outlined),
                              title: Text(
                                '${resource.name} → ${project.name}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(allocation.role),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                tooltip: 'Remove allocation',
                                onPressed: () =>
                                    _confirmDelete(context, ref, allocation.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // BUG FIX: deleting an allocation had no confirmation — easy to mis-tap.
  void _confirmDelete(
      BuildContext context, WidgetRef ref, String allocationId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove allocation?'),
        content: const Text(
            'This will permanently remove the allocation record.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(allocationNotifierProvider.notifier)
                  .removeAllocation(allocationId);
            },
            style:
                FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
