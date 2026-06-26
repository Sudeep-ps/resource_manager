class ProjectEntity {
  final String id;
  final String name;
  final String manager;
  final DateTime deadline;
  final double budget;
  final String stage;
  final String description;

  const ProjectEntity({
    required this.id,
    required this.name,
    required this.manager,
    required this.deadline,
    required this.budget,
    required this.stage,
    required this.description,
  });

  factory ProjectEntity.fromMap(Map<String, dynamic> map) {
    return ProjectEntity(
      id: map['id'] as String,
      name: map['name'] as String,
      manager: map['manager'] as String,
      deadline: DateTime.parse(map['deadline'] as String),
      budget: (map['budget'] as num).toDouble(),
      stage: map['stage'] as String,
      description: map['description'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'manager': manager,
      'deadline': deadline.toIso8601String(),
      'budget': budget,
      'stage': stage,
      'description': description,
    };
  }
}
