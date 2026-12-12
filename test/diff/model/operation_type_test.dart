import 'package:checks/checks.dart';
import 'package:more/diff.dart';
import 'package:test/scaffolding.dart';

void main() {
  group('operation type', () {
    test('values', () {
      check(DiffOperationType.values).deepEquals([
        DiffOperationType.replace,
        DiffOperationType.delete,
        DiffOperationType.insert,
        DiffOperationType.equal,
      ]);
    });
    test('names', () {
      check(DiffOperationType.replace.name).equals('replace');
      check(DiffOperationType.delete.name).equals('delete');
      check(DiffOperationType.insert.name).equals('insert');
      check(DiffOperationType.equal.name).equals('equal');
    });
  });
}
