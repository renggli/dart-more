import 'package:checks/checks.dart';
import 'package:more/diff.dart';
import 'package:test/scaffolding.dart';

import '../test_utils.dart';

void main() {
  group('operation', () {
    const operation = DiffOperation(
      DiffOperationType.equal,
      sourceStart: 1,
      sourceEnd: 2,
      targetStart: 2,
      targetEnd: 3,
    );
    const other = DiffOperation(
      DiffOperationType.replace,
      sourceStart: 4,
      sourceEnd: 5,
      targetStart: 6,
      targetEnd: 7,
    );

    test('properties', () {
      check(operation)
        ..type.equals(DiffOperationType.equal)
        ..sourceStart.equals(1)
        ..sourceEnd.equals(2)
        ..targetStart.equals(2)
        ..targetEnd.equals(3);
    });

    test('empty', () {
      check(DiffOperation.empty)
        ..type.equals(DiffOperationType.equal)
        ..sourceStart.equals(0)
        ..sourceEnd.equals(0)
        ..targetStart.equals(0)
        ..targetEnd.equals(0);
    });

    test('toString', () {
      check(operation.toString()).endsWith(
        'DiffOperationType.equal, sourceStart: 1, sourceEnd: 2, targetStart: 2, targetEnd: 3)',
      );
    });

    test('equality and hashCode', () {
      check(operation == other).isFalse;
      check(operation == operation).isTrue;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.equal,
              sourceStart: 1,
              sourceEnd: 2,
              targetStart: 2,
              targetEnd: 3,
            ),
      ).isTrue;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.delete,
              sourceStart: 1,
              sourceEnd: 2,
              targetStart: 2,
              targetEnd: 3,
            ),
      ).isFalse;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.equal,
              sourceStart: 9,
              sourceEnd: 2,
              targetStart: 2,
              targetEnd: 3,
            ),
      ).isFalse;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.equal,
              sourceStart: 1,
              sourceEnd: 9,
              targetStart: 2,
              targetEnd: 3,
            ),
      ).isFalse;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.equal,
              sourceStart: 1,
              sourceEnd: 2,
              targetStart: 9,
              targetEnd: 3,
            ),
      ).isFalse;
      check(
        operation ==
            const DiffOperation(
              DiffOperationType.equal,
              sourceStart: 1,
              sourceEnd: 2,
              targetStart: 2,
              targetEnd: 9,
            ),
      ).isFalse;
      check(operation.hashCode).not(.it()..equals(other.hashCode));
      check(operation.hashCode).equals(
        const DiffOperation(
          DiffOperationType.equal,
          sourceStart: 1,
          sourceEnd: 2,
          targetStart: 2,
          targetEnd: 3,
        ).hashCode,
      );
    });
  });
}
