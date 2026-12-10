// ប្តូរ 'computer_inventory' ទៅជាឈ្មោះ package ក្នុង pubspec.yaml របស់អ្នក ប្រសិនបើខុសគ្នា
import 'package:computer_inven/data/models/computer.dart';
import 'package:computer_inven/providers/filter_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Computer _pc({
  int? id,
  String code = 'PC-001',
  String brand = 'Dell',
  String model = 'Optiplex',
  String user = 'Sok',
  int dept = 1,
  ComputerType type = ComputerType.desktop,
  ComputerStatus status = ComputerStatus.working,
}) =>
    Computer(
      id: id,
      assetCode: code,
      brand: brand,
      model: model,
      userName: user,
      departmentId: dept,
      type: type,
      status: status,
    );

void main() {
  group('Computer model', () {
    test('toMap/fromMap round trip keeps all fields', () {
      final original = Computer(
        id: 7,
        assetCode: 'PC-007',
        brand: 'HP',
        model: 'ProBook',
        type: ComputerType.laptop,
        cpu: 'i5',
        ram: '8GB',
        storage: '256GB SSD',
        os: 'Windows 11',
        serialNumber: 'SN123',
        ipAddress: '192.168.1.10',
        userName: 'Dara',
        departmentId: 3,
        status: ComputerStatus.repairing,
        purchaseDate: DateTime(2024, 5, 20),
        photoPath: '123.jpg',
        note: 'សាកល្បង',
      );

      final copy = Computer.fromMap(original.toMap());

      expect(copy.id, 7);
      expect(copy.assetCode, 'PC-007');
      expect(copy.type, ComputerType.laptop);
      expect(copy.status, ComputerStatus.repairing);
      expect(copy.ram, '8GB');
      expect(copy.storage, '256GB SSD');
      expect(copy.departmentId, 3);
      expect(copy.purchaseDate, DateTime(2024, 5, 20));
      expect(copy.photoPath, '123.jpg');
      expect(copy.note, 'សាកល្បង');
    });

    test('unknown enum names fall back to defaults', () {
      expect(ComputerType.fromName('???'), ComputerType.desktop);
      expect(ComputerStatus.fromName(null), ComputerStatus.working);
    });
  });

  group('ComputerFilter', () {
    test('empty filter matches everything and is inactive', () {
      const f = ComputerFilter();
      expect(f.isActive, isFalse);
      expect(f.matches(_pc()), isTrue);
    });

    test('query is case-insensitive and searches several fields', () {
      expect(const ComputerFilter(query: 'dell').matches(_pc()), isTrue);
      expect(const ComputerFilter(query: 'SOK').matches(_pc()), isTrue);
      expect(const ComputerFilter(query: 'pc-001').matches(_pc()), isTrue);
      expect(const ComputerFilter(query: 'lenovo').matches(_pc()), isFalse);
    });

    test('department, status and type filters combine with AND', () {
      final c = _pc(dept: 2, status: ComputerStatus.broken);

      expect(const ComputerFilter(departmentId: 2).matches(c), isTrue);
      expect(const ComputerFilter(departmentId: 1).matches(c), isFalse);
      expect(const ComputerFilter(status: ComputerStatus.broken).matches(c),
          isTrue);
      expect(
          const ComputerFilter(departmentId: 2, status: ComputerStatus.working)
              .matches(c),
          isFalse);
      expect(const ComputerFilter(type: ComputerType.laptop).matches(c),
          isFalse);
    });
  });
}
