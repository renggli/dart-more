import 'package:meta/meta.dart';

import '../../printer/object/object.dart';
import '../../printer/to_string.dart';
import 'operation_type.dart';

/// Encapsulates an operation when comparing two inputs.
@immutable
class DiffOperation with ToStringPrinter {
  /// Constructs a new operation.
  const new(
    this.type, {
    required this.sourceStart,
    required this.sourceEnd,
    required this.targetStart,
    required this.targetEnd,
  });

  /// Empty operation spanning zero elements at index `0`.
  static const empty = DiffOperation(
    DiffOperationType.equal,
    sourceStart: 0,
    sourceEnd: 0,
    targetStart: 0,
    targetEnd: 0,
  );

  /// The type of the operation.
  final DiffOperationType type;

  /// The start of the operation in the source.
  final int sourceStart;

  /// The end of the operation in the source (exclusive).
  final int sourceEnd;

  /// The start of the operation in the target.
  final int targetStart;

  /// The end of the operation in the target (exclusive).
  final int targetEnd;

  @override
  bool operator ==(Object other) =>
      other is DiffOperation &&
      type == other.type &&
      sourceStart == other.sourceStart &&
      sourceEnd == other.sourceEnd &&
      targetStart == other.targetStart &&
      targetEnd == other.targetEnd;

  @override
  int get hashCode =>
      Object.hash(type, sourceStart, sourceEnd, targetStart, targetEnd);

  @override
  ObjectPrinter get toStringPrinter => super.toStringPrinter
    ..addValue(type)
    ..addValue(sourceStart, name: 'sourceStart')
    ..addValue(sourceEnd, name: 'sourceEnd')
    ..addValue(targetStart, name: 'targetStart')
    ..addValue(targetEnd, name: 'targetEnd');
}
