import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/app_router.dart';

class ProjectPage extends ConsumerStatefulWidget {
  const ProjectPage({super.key});

  @override
  ConsumerState<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends ConsumerState<ProjectPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // BUG FIX: same as resource_page – attach listener for programmatic changes
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(projectListProvider.notifier).search(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectListProvider);
    final projects = state.projects;

    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name, manager or stage…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: state.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: projects.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off,
                                size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text('No matching projects.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: projects.length,
                        itemBuilder: (context, index) {
                          final project = projects[index];
                          final stageColor = _stageColor(project.stage);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: stageColor.withOpacity(0.15),
                                child: Text(
                                  project.name[0],
                                  style: TextStyle(
                                      color: stageColor,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(project.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                  '${project.manager} • ${project.stage}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Chip(
                                    label: Text(project.stage,
                                        style: TextStyle(
                                            color: stageColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600)),
                                    backgroundColor:
                                        stageColor.withOpacity(0.12),
                                    side: BorderSide.none,
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoute.projectDetail,
                                arguments: project.id,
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

  Color _stageColor(String stage) {
    switch (stage.toLowerCase()) {
      case 'planning':
        return Colors.blue.shade700;
      case 'execution':
        return Colors.orange.shade700;
      case 'review':
        return Colors.purple.shade700;
      case 'completed':
        return Colors.green.shade700;
      default:
        return Colors.blueGrey.shade700;
    }
  }
}
