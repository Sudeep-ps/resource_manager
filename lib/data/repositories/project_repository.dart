import '../../domain/entities/project.dart';

class ProjectRepository {
  final List<ProjectEntity> _projects = [
    ProjectEntity(
      id: 'p1',
      name: 'Mobile CRM Launch',
      manager: 'Alyssa Carter',
      deadline: DateTime(2026, 9, 30),
      budget: 120000,
      stage: 'Planning',
      description:
          'Prepare and launch the mobile customer relationship management platform.',
    ),
    ProjectEntity(
      id: 'p2',
      name: 'Hybrid Work Upgrade',
      manager: 'Marcus Lee',
      deadline: DateTime(2026, 12, 15),
      budget: 89000,
      stage: 'Execution',
      description:
          'Upgrade office resources to support hybrid collaboration and remote teams.',
    ),
    ProjectEntity(
      id: 'p3',
      name: 'Client Training Program',
      manager: 'Priya Sharma',
      deadline: DateTime(2026, 11, 20),
      budget: 56000,
      stage: 'Review',
      description:
          'Run training sessions for clients and partners on the new product suite.',
    ),
  ];

  List<ProjectEntity> fetchProjects() {
    return List.unmodifiable(_projects);
  }

  ProjectEntity? getProjectById(String id) {
    try {
      return _projects.firstWhere((project) => project.id == id);
    } catch (_) {
      return null;
    }
  }

  List<ProjectEntity> searchProjects(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return fetchProjects();
    }
    return _projects.where((project) {
      return project.name.toLowerCase().contains(normalized) ||
          project.manager.toLowerCase().contains(normalized) ||
          project.stage.toLowerCase().contains(normalized);
    }).toList();
  }
}
