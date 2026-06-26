import '../../domain/entities/resource.dart';

class ResourceRepository {
  final List<ResourceEntity> _resources = const [
    ResourceEntity(
      id: 'r1',
      name: 'MacBook Pro',
      category: 'Hardware',
      status: 'In stock',
      available: true,
      location: 'HQ Storage',
      quantity: 6,
      assignedProjectId: 'p1',
      description:
          '16-inch MacBook Pro available for software and design teams.',
    ),
    ResourceEntity(
      id: 'r2',
      name: 'Projector Kit',
      category: 'Equipment',
      status: 'Assigned',
      available: false,
      location: 'Conference Room',
      quantity: 2,
      assignedProjectId: 'p2',
      description: 'Portable projector kit for client demos and team reviews.',
    ),
    ResourceEntity(
      id: 'r3',
      name: 'Training Room',
      category: 'Space',
      status: 'Available',
      available: true,
      location: 'Building B',
      quantity: 1,
      assignedProjectId: null,
      description:
          'Flexible training space for workshops and onboarding sessions.',
    ),
    ResourceEntity(
      id: 'r4',
      name: 'Tesla Model 3',
      category: 'Transport',
      status: 'In maintenance',
      available: false,
      location: 'Garage',
      quantity: 1,
      assignedProjectId: null,
      description:
          'Company vehicle used for on-site client visits and deliveries.',
    ),
  ];

  List<ResourceEntity> fetchResources() {
    return List.unmodifiable(_resources);
  }

  ResourceEntity? getResourceById(String id) {
    try {
      return _resources.firstWhere((resource) => resource.id == id);
    } catch (_) {
      return null;
    }
  }

  List<ResourceEntity> searchResources(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return fetchResources();
    }
    return _resources.where((resource) {
      return resource.name.toLowerCase().contains(normalized) ||
          resource.category.toLowerCase().contains(normalized) ||
          resource.status.toLowerCase().contains(normalized);
    }).toList();
  }

  List<ResourceEntity> resourcesForProject(String projectId) {
    return _resources
        .where((resource) => resource.assignedProjectId == projectId)
        .toList();
  }
}
