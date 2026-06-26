import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/app_router.dart';
import '../../domain/entities/resource.dart';

class ResourcePage extends ConsumerStatefulWidget {
  const ResourcePage({super.key});

  @override
  ConsumerState<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends ConsumerState<ResourcePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // BUG FIX: listener was missing; onChanged alone is not enough if user
    // pastes or clears text programmatically.
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(resourceListProvider.notifier).search(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourceListProvider);
    final resources = state.resources;

    return Scaffold(
      appBar: AppBar(title: const Text('Resources')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name, category or status…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: state.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          // BUG FIX: there was no way to clear the search
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              if (state.query.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${resources.length} result${resources.length == 1 ? '' : 's'} for "${state.query}"',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey.shade600),
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: resources.isEmpty
                    ? const _EmptyState(
                        icon: Icons.search_off,
                        message: 'No resources match your search.')
                    : ListView.builder(
                        itemCount: resources.length,
                        itemBuilder: (context, index) {
                          final resource = resources[index];
                          return _ResourceListTile(
                            resource: resource,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoute.resourceDetail,
                              arguments: resource.id,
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
}

class _ResourceListTile extends StatelessWidget {
  const _ResourceListTile({required this.resource, required this.onTap});

  final ResourceEntity resource;
  final VoidCallback onTap;

  Color get _statusColor =>
      resource.available ? Colors.green.shade700 : Colors.orange.shade700;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _statusColor.withOpacity(0.12),
          child: Icon(_categoryIcon(resource.category),
              color: _statusColor, size: 20),
        ),
        title: Text(resource.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${resource.category} • ${resource.location}'),
        trailing: Chip(
          label: Text(
            resource.available ? 'Available' : resource.status,
            style: TextStyle(
                color: _statusColor,
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
          backgroundColor: _statusColor.withOpacity(0.1),
          side: BorderSide.none,
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
        onTap: onTap,
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'hardware':
        return Icons.laptop_mac;
      case 'equipment':
        return Icons.videocam_outlined;
      case 'space':
        return Icons.meeting_room_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(message,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
