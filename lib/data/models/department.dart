class Department {
  final int? id;
  final String name;
  final DateTime createdAt;
  final int? createdBy;
  final String? createdByName; // មកពី JOIN ជាមួយតារាង users

  Department({
    this.id,
    required this.name,
    DateTime? createdAt,
    this.createdBy,
    this.createdByName,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
        'created_by': createdBy,
      };

  factory Department.fromMap(Map<String, dynamic> map) => Department(
        id: map['id'] as int?,
        name: map['name'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        createdBy: map['created_by'] as int?,
        createdByName: map['created_by_name'] as String?,
      );

  Department copyWith({int? id, String? name}) => Department(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt,
        createdBy: createdBy,
        createdByName: createdByName,
      );
}
