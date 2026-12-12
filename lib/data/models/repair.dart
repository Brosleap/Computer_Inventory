/// ប្រវត្តិជួសជុលរបស់ computer មួយគ្រឿង
class Repair {
  final int? id;
  final int computerId;
  final DateTime repairDate;
  final String problem; // បញ្ហា/ការខូច
  final String solution; // ការជួសជុលដែលបានធ្វើ
  final double? cost; // តម្លៃ (USD)
  final String technician; // អ្នកជួសជុល / ហាង
  final int? createdBy;
  final String? createdByName; // មកពី JOIN ជាមួយតារាង users
  final DateTime createdAt;

  Repair({
    this.id,
    required this.computerId,
    required this.repairDate,
    required this.problem,
    this.solution = '',
    this.cost,
    this.technician = '',
    this.createdBy,
    this.createdByName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'computer_id': computerId,
        'repair_date': repairDate.toIso8601String(),
        'problem': problem,
        'solution': solution,
        'cost': cost,
        'technician': technician,
        'created_by': createdBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory Repair.fromMap(Map<String, dynamic> m) => Repair(
        id: m['id'] as int?,
        computerId: m['computer_id'] as int,
        repairDate: DateTime.parse(m['repair_date'] as String),
        problem: m['problem'] as String,
        solution: (m['solution'] ?? '') as String,
        cost: (m['cost'] as num?)?.toDouble(),
        technician: (m['technician'] ?? '') as String,
        createdBy: m['created_by'] as int?,
        createdByName: m['created_by_name'] as String?,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}
