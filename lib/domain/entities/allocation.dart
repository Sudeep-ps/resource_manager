class AllocationEntity {
  final String id;
  final String resourceId;
  final String projectId;
  final String role;
  final DateTime allocatedAt;

  const AllocationEntity({
    required this.id,
    required this.resourceId,
    required this.projectId,
    required this.role,
    required this.allocatedAt,
  });

  factory AllocationEntity.fromMap(Map<String, dynamic> map) {
    return AllocationEntity(
      id: map['id'] as String,
      resourceId: map['resourceId'] as String,
      projectId: map['projectId'] as String,
      role: map['role'] as String,
      allocatedAt: DateTime.parse(map['allocatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'resourceId': resourceId,
      'projectId': projectId,
      'role': role,
      'allocatedAt': allocatedAt.toIso8601String(),
    };
  }
}
