class ResourceEntity {
  final String id;
  final String name;
  final String category;
  final String status;
  final bool available;
  final String location;
  final int quantity;
  final String? assignedProjectId;
  final String description;

  const ResourceEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.available,
    required this.location,
    required this.quantity,
    this.assignedProjectId,
    required this.description,
  });

  factory ResourceEntity.fromMap(Map<String, dynamic> map) {
    return ResourceEntity(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      status: map['status'] as String,
      available: map['available'] as bool,
      location: map['location'] as String,
      quantity: map['quantity'] as int,
      assignedProjectId: map['assignedProjectId'] as String?,
      description: map['description'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'status': status,
      'available': available,
      'location': location,
      'quantity': quantity,
      'assignedProjectId': assignedProjectId,
      'description': description,
    };
  }

  ResourceEntity copyWith({
    String? id,
    String? name,
    String? category,
    String? status,
    bool? available,
    String? location,
    int? quantity,
    String? assignedProjectId,
    String? description,
  }) {
    return ResourceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      status: status ?? this.status,
      available: available ?? this.available,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      assignedProjectId: assignedProjectId ?? this.assignedProjectId,
      description: description ?? this.description,
    );
  }
}
