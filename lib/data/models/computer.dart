enum ComputerStatus {
  working('ប្រើបាន'),
  broken('ខូច'),
  repairing('កំពុងជួសជុល');

  final String label;
  const ComputerStatus(this.label);

  static ComputerStatus fromName(String? name) => ComputerStatus.values
      .firstWhere((e) => e.name == name, orElse: () => ComputerStatus.working);
}

enum ComputerType {
  desktop('Desktop'),
  laptop('Laptop'),
  allInOne('All-in-one');

  final String label;
  const ComputerType(this.label);

  static ComputerType fromName(String? name) => ComputerType.values
      .firstWhere((e) => e.name == name, orElse: () => ComputerType.desktop);
}

class Computer {
  final int? id;
  final String assetCode;
  final String brand;
  final String model;
  final ComputerType type;
  final String cpu;
  final String ram;
  final String storage;
  final String os;
  final String serialNumber;
  final String ipAddress;
  final String userName;
  final int departmentId;
  final ComputerStatus status;
  final DateTime? purchaseDate;
  final String? photoPath;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  Computer({
    this.id,
    required this.assetCode,
    this.brand = '',
    this.model = '',
    this.type = ComputerType.desktop,
    this.cpu = '',
    this.ram = '',
    this.storage = '',
    this.os = '',
    this.serialNumber = '',
    this.ipAddress = '',
    this.userName = '',
    required this.departmentId,
    this.status = ComputerStatus.working,
    this.purchaseDate,
    this.photoPath,
    this.note = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'asset_code': assetCode,
        'brand': brand,
        'model': model,
        'type': type.name,
        'cpu': cpu,
        'ram': ram,
        'storage': storage,
        'os': os,
        'serial_number': serialNumber,
        'ip_address': ipAddress,
        'user_name': userName,
        'department_id': departmentId,
        'status': status.name,
        'purchase_date': purchaseDate?.toIso8601String(),
        'photo_path': photoPath,
        'note': note,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory Computer.fromMap(Map<String, dynamic> m) => Computer(
        id: m['id'] as int?,
        assetCode: m['asset_code'] as String,
        brand: (m['brand'] ?? '') as String,
        model: (m['model'] ?? '') as String,
        type: ComputerType.fromName(m['type'] as String?),
        cpu: (m['cpu'] ?? '') as String,
        ram: (m['ram'] ?? '') as String,
        storage: (m['storage'] ?? '') as String,
        os: (m['os'] ?? '') as String,
        serialNumber: (m['serial_number'] ?? '') as String,
        ipAddress: (m['ip_address'] ?? '') as String,
        userName: (m['user_name'] ?? '') as String,
        departmentId: m['department_id'] as int,
        status: ComputerStatus.fromName(m['status'] as String?),
        purchaseDate: m['purchase_date'] == null
            ? null
            : DateTime.parse(m['purchase_date'] as String),
        photoPath: m['photo_path'] as String?,
        note: (m['note'] ?? '') as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
