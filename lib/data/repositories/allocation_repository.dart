import '../../domain/entities/allocation.dart';

class AllocationRepository {
  final List<AllocationEntity> _allocations = [
    AllocationEntity(
      id: 'a1',
      resourceId: 'r1',
      projectId: 'p1',
      role: 'Development Laptop',
      allocatedAt: DateTime(2026, 6, 1),
    ),
    AllocationEntity(
      id: 'a2',
      resourceId: 'r2',
      projectId: 'p2',
      role: 'Presentation Equipment',
      allocatedAt: DateTime(2026, 6, 12),
    ),
  ];

  List<AllocationEntity> fetchAllocations() {
    return List.unmodifiable(_allocations);
  }

  List<AllocationEntity> fetchAllocationsForProject(String projectId) {
    return _allocations
        .where((allocation) => allocation.projectId == projectId)
        .toList();
  }

  List<AllocationEntity> fetchAllocationsForResource(String resourceId) {
    return _allocations
        .where((allocation) => allocation.resourceId == resourceId)
        .toList();
  }

  void addAllocation(AllocationEntity allocation) {
    _allocations.add(allocation);
  }

  void removeAllocation(String allocationId) {
    _allocations.removeWhere((allocation) => allocation.id == allocationId);
  }
}
