import '../strategy.dart';

/// {@template more.graph.is_bipartite}
/// Checks if a graph is bipartite.
///
/// A graph is bipartite if the vertices can be divided into two disjoint and
/// independent sets, U and V, such that every edge connects a vertex in U to
/// one in V. This is equivalent to checking if the graph is 2-colorable or
/// has no odd-length cycles.
///
/// The algorithm traverses the graph using a breadth-first search approach. It
/// handles disconnected graphs by iterating through all vertices.
///
/// See https://en.wikipedia.org/wiki/Bipartite_graph.
/// {@endtemplate}
bool isBipartite<V>({
  required Iterable<V> vertices,
  Iterable<V> Function(V vertex)? neighboursOf,
  Iterable<V> Function(V vertex)? successorsOf,
  StorageStrategy<V>? vertexStrategy,
}) =>
    bipartiteColoring<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      successorsOf: successorsOf,
      vertexStrategy: vertexStrategy,
    ) !=
    null;

/// {@template more.graph.bipartite_coloring}
/// Computes a 2-coloring of a bipartite graph, or returns `null` if the graph
/// is not bipartite.
///
/// The returned map assigns each vertex to a boolean partition (`true` or `false`).
/// {@endtemplate}
Map<V, bool>? bipartiteColoring<V>({
  required Iterable<V> vertices,
  Iterable<V> Function(V vertex)? neighboursOf,
  Iterable<V> Function(V vertex)? successorsOf,
  StorageStrategy<V>? vertexStrategy,
}) {
  final getNeighbours = neighboursOf ?? successorsOf;
  if (getNeighbours == null) {
    throw ArgumentError('Either neighboursOf or successorsOf must be provided');
  }
  vertexStrategy ??= StorageStrategy.defaultStrategy();
  final colors = vertexStrategy.createMap<bool>();
  final queue = <V>[];
  for (final vertex in vertices) {
    if (colors.containsKey(vertex)) continue;
    colors[vertex] = true;
    queue.add(vertex);
    while (queue.isNotEmpty) {
      final source = queue.removeLast();
      final sourceColor = colors[source]!;
      for (final target in getNeighbours(source)) {
        if (colors.containsKey(target)) {
          final targetColor = colors[target]!;
          if (sourceColor == targetColor) {
            return null;
          }
        } else {
          colors[target] = !sourceColor;
          queue.add(target);
        }
      }
    }
  }
  return colors;
}
