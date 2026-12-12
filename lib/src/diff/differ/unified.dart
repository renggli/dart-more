import '../differ.dart';
import '../model/operation_type.dart';
import '../sequence_matcher.dart';

/// Generates the unified format (`diff -u`).
///
/// See https://en.wikipedia.org/wiki/Diff#Unified_format.
///
/// The unified format inherits the technical improvements made by the context
/// format, but produces a smaller diff with old and new text presented
/// immediately adjacent.
class UnifiedDiffer extends Differ {
  /// Creates a unified differ with [context] lines of unchanged text.
  const new({this.context = 3}) : assert(context >= 0);

  /// The number of unchanged lines shown above and below a change.
  final int context;

  @override
  Iterable<String> compareLines(
    Iterable<String> source,
    Iterable<String> target, {
    String? sourceLabel,
    String? targetLabel,
  }) {
    if (context < 0) throw ArgumentError.value(context, 'context');
    return _compareLines(
      source,
      target,
      sourceLabel: sourceLabel,
      targetLabel: targetLabel,
    );
  }

  Iterable<String> _compareLines(
    Iterable<String> source,
    Iterable<String> target, {
    String? sourceLabel,
    String? targetLabel,
  }) sync* {
    final sourceList = source is List<String>
        ? source
        : source.toList(growable: false);
    final targetList = target is List<String>
        ? target
        : target.toList(growable: false);
    final matcher = SequenceMatcher(source: sourceList, target: targetList);
    var started = false;
    for (final group in matcher.groupedOperations(context: context)) {
      if (!started) {
        started = true;
        if (sourceLabel != null) yield '--- $sourceLabel';
        if (targetLabel != null) yield '+++ $targetLabel';
      }
      final sourceRange = _range(group.first.sourceStart, group.last.sourceEnd);
      final targetRange = _range(group.first.targetStart, group.last.targetEnd);
      yield '@@ -$sourceRange +$targetRange @@';
      for (final operation in group) {
        if (operation.type == DiffOperationType.equal) {
          yield* _dump(
            ' ',
            sourceList,
            operation.sourceStart,
            operation.sourceEnd,
          );
        }
        if (operation.type == DiffOperationType.replace ||
            operation.type == DiffOperationType.delete) {
          yield* _dump(
            '-',
            sourceList,
            operation.sourceStart,
            operation.sourceEnd,
          );
        }
        if (operation.type == DiffOperationType.replace ||
            operation.type == DiffOperationType.insert) {
          yield* _dump(
            '+',
            targetList,
            operation.targetStart,
            operation.targetEnd,
          );
        }
      }
    }
  }
}

Iterable<String> _dump(
  String tag,
  List<String> list,
  int start,
  int end,
) sync* {
  for (var i = start; i < end; i++) {
    yield '$tag${list[i]}';
  }
}

String _range(int start, int stop) {
  var beginning = start + 1;
  final length = stop - start;
  if (length == 1) return '$beginning';
  if (length == 0) beginning--;
  return '$beginning,$length';
}
