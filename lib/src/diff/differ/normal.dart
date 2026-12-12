import '../differ.dart';
import '../model/operation_type.dart';
import '../sequence_matcher.dart';

/// Generates the [normal output](https://en.wikipedia.org/wiki/Diff#Usage)
/// format of `diff`.
///
/// In this format, `a` stands for added, `d` for deleted and `c` for changed.
/// Line numbers of the original file appear before a/d/c and those of the new
/// file appear after. The less-than and greater-than signs (at the beginning
/// of lines that are added, deleted or changed) indicate which file the lines
/// appear in. Addition lines are added to the original file to appear in the
/// new file. Deletion lines are deleted from the original file to be missing
/// in the new file.
///
/// By default, lines common to both files are not shown. Lines that have moved
/// are shown as added at their new location and as deleted from their old
/// location.
class NormalDiffer extends Differ {
  /// Creates a normal differ.
  const new();

  @override
  Iterable<String> compareLines(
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
    for (final operation in matcher.operations) {
      final sourceRange = _range(operation.sourceStart, operation.sourceEnd);
      final targetRange = _range(operation.targetStart, operation.targetEnd);
      switch (operation.type) {
        case DiffOperationType.replace:
          yield '${sourceRange}c$targetRange';
          yield* _dump(
            '<',
            sourceList,
            operation.sourceStart,
            operation.sourceEnd,
          );
          yield '---';
          yield* _dump(
            '>',
            targetList,
            operation.targetStart,
            operation.targetEnd,
          );
        case DiffOperationType.delete:
          yield '${sourceRange}d$targetRange';
          yield* _dump(
            '<',
            sourceList,
            operation.sourceStart,
            operation.sourceEnd,
          );
        case DiffOperationType.insert:
          yield '${sourceRange}a$targetRange';
          yield* _dump(
            '>',
            targetList,
            operation.targetStart,
            operation.targetEnd,
          );
        case DiffOperationType.equal:
          break;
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
    yield '$tag ${list[i]}';
  }
}

String _range(int start, int stop) {
  var beginning = start + 1;
  final length = stop - start;
  if (length == 0) beginning--;
  if (length <= 1) return '$beginning';
  return '$beginning,${beginning + length - 1}';
}
