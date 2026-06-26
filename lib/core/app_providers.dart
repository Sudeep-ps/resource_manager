import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/allocation_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/resource_repository.dart';
import '../domain/entities/allocation.dart';
import '../domain/entities/project.dart';
import '../domain/entities/resource.dart';

final resourceRepositoryProvider = Provider<ResourceRepository>((ref) {
  return ResourceRepository();
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository();
});

final allocationRepositoryProvider = Provider<AllocationRepository>((ref) {
  return AllocationRepository();
});

class ResourceListState {
  final List<ResourceEntity> resources;
  final String query;

  const ResourceListState({required this.resources, this.query = ''});

  ResourceListState copyWith({List<ResourceEntity>? resources, String? query}) {
    return ResourceListState(
      resources: resources ?? this.resources,
      query: query ?? this.query,
    );
  }
}

class ResourceListNotifier extends StateNotifier<ResourceListState> {
  ResourceListNotifier(this._repository)
      : super(ResourceListState(resources: _repository.fetchResources()));

  final ResourceRepository _repository;

  void search(String query) {
    final resources = _repository.searchResources(query);
    state = state.copyWith(resources: resources, query: query);
  }

  void refresh() {
    state = state.copyWith(resources: _repository.fetchResources());
  }
}

final resourceListProvider =
    StateNotifierProvider<ResourceListNotifier, ResourceListState>((ref) {
  final repository = ref.watch(resourceRepositoryProvider);
  return ResourceListNotifier(repository);
});

class ProjectListState {
  final List<ProjectEntity> projects;
  final String query;

  const ProjectListState({required this.projects, this.query = ''});

  ProjectListState copyWith({List<ProjectEntity>? projects, String? query}) {
    return ProjectListState(
      projects: projects ?? this.projects,
      query: query ?? this.query,
    );
  }
}

class ProjectListNotifier extends StateNotifier<ProjectListState> {
  ProjectListNotifier(this._repository)
      : super(ProjectListState(projects: _repository.fetchProjects()));

  final ProjectRepository _repository;

  void search(String query) {
    final projects = _repository.searchProjects(query);
    state = state.copyWith(projects: projects, query: query);
  }

  void refresh() {
    state = state.copyWith(projects: _repository.fetchProjects());
  }
}

final projectListProvider =
    StateNotifierProvider<ProjectListNotifier, ProjectListState>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return ProjectListNotifier(repository);
});

class AllocationState {
  final List<AllocationEntity> allocations;

  const AllocationState({required this.allocations});

  AllocationState copyWith({List<AllocationEntity>? allocations}) {
    return AllocationState(allocations: allocations ?? this.allocations);
  }
}

class AllocationNotifier extends StateNotifier<AllocationState> {
  AllocationNotifier(this._repository)
      : super(AllocationState(allocations: _repository.fetchAllocations()));

  final AllocationRepository _repository;

  void addAllocation(String resourceId, String projectId, String role) {
    final allocation = AllocationEntity(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      resourceId: resourceId,
      projectId: projectId,
      role: role,
      allocatedAt: DateTime.now(),
    );
    _repository.addAllocation(allocation);
    state = state.copyWith(allocations: _repository.fetchAllocations());
  }

  void removeAllocation(String allocationId) {
    _repository.removeAllocation(allocationId);
    state = state.copyWith(allocations: _repository.fetchAllocations());
  }
}

final allocationNotifierProvider =
    StateNotifierProvider<AllocationNotifier, AllocationState>((ref) {
  final repository = ref.watch(allocationRepositoryProvider);
  return AllocationNotifier(repository);
});
