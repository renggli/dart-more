import 'package:collection/collection.dart';

import '../collection/iterable/repeat_element.dart';
import '../printer/iterable.dart';
import '../printer/object/object.dart';
import '../printer/printer.dart';
import '../printer/sequence.dart';
import '../printer/to_string.dart';
import 'edge.dart';

/// A [path](https://en.wikipedia.org/wiki/Glossary_of_graph_theory#path)
/// within a graph connects a series of [vertices] through their respective
/// [edges] and [values].
class GraphPath<V, E> with ToStringPrinter {
  /// Constructs a path from an iterable of vertices and corresponding values.
  factory fromVertices(Iterable<V> vertices, {Iterable<E>? values}) {
    final list = vertices.toList(growable: false);
    if (list.isEmpty) {
      throw ArgumentError.value(
        vertices,
        'vertices',
        'Path must contain at least one vertex',
      );
    }
    final valueList = values?.toList(growable: false);
    if (valueList != null && valueList.length != list.length - 1) {
      throw ArgumentError.value(
        values,
        'values',
        'Expected ${list.length - 1} values, got ${valueList.length}',
      );
    }
    return GraphPath._(
      vertices: list,
      values:
          valueList ??
          (list.length <= 1
              ? const []
              : repeat<E>(null as E, count: list.length - 1)),
    );
  }

  /// Constructs a path from an iterable of [Edge] instances.
  factory fromEdges(Iterable<Edge<V, E>> edges) {
    final list = edges.toList(growable: false);
    if (list.isEmpty) {
      throw ArgumentError.value(
        edges,
        'edges',
        'Path must contain at least one edge',
      );
    }
    return GraphPath._(
      vertices: [list.first.source, ...list.map((edge) => edge.target)],
      values: list.map((edge) => edge.value),
    );
  }

  /// Internal constructor.
  new _({required Iterable<V> vertices, required Iterable<E> values})
    : vertices = vertices.toList(growable: false),
      values = values.toList(growable: false),
      assert(vertices.isNotEmpty),
      assert(vertices.length - 1 == values.length);

  /// The vertices on this path.
  final List<V> vertices;

  /// The values on this path.
  final List<E> values;

  /// The start vertex of this path.
  V get source => vertices.first;

  /// The end vertex of this path.
  V get target => vertices.last;

  /// The edges on this path.
  Iterable<Edge<V, E>> get edges sync* {
    for (var i = 0; i < values.length; i++) {
      yield Edge<V, E>.directed(vertices[i], vertices[i + 1], value: values[i]);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphPath<V, E> &&
          vertices.length == other.vertices.length &&
          ListEquality<V>().equals(vertices, other.vertices) &&
          ListEquality<E>().equals(values, other.values));

  @override
  int get hashCode =>
      ListEquality<V>().hash(vertices) ^ ListEquality<E>().hash(values);

  @override
  ObjectPrinter get toStringPrinter => super.toStringPrinter
    ..addValue(
      vertices,
      printer: Printer<V>.standard().iterable(
        separator: ' → ',
        leadingItems: 3,
        trailingItems: 3,
        afterPrinter: vertices.length > 6
            ? Printer.literal(' (${vertices.length} total)')
            : null,
      ),
    )
    ..addValue(
      values,
      name: 'values',
      printer: Printer<E>.standard()
          .iterable(leadingItems: 3, trailingItems: 3)
          .around('[', ']'),
      omitPredicate: (values) => values.every((each) => each == null),
    )
    ..addValue(
      this is GraphPath<V, num> ? (this as GraphPath<V, num>).cost : null,
      name: 'cost',
      omitNull: true,
    );
}

/// Extension on [GraphPath] where edge values are numbers.
extension NumericPathExtension<V> on GraphPath<V, num> {
  /// Computes the sum of all values along the edges of this path.
  num get cost => values.fold(0, (a, b) => a + b);
}
