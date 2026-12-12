import 'package:collection/collection.dart';

import '../../../functional/types/constant.dart';
import '../../errors.dart';
import '../../path.dart';
import '../../strategy.dart';
import 'utils.dart';

/// A-Star search algorithm.
///
/// See https://en.wikipedia.org/wiki/A*_search_algorithm.
Iterable<GraphPath<V, num>> aStarSearch<V>({
  required Iterable<V> startVertices,
  required bool Function(V vertex) targetPredicate,
  required Iterable<V> Function(V vertex) successorsOf,
  required num Function(V source) costEstimate,
  num Function(V source, V target)? edgeCost,
  bool includeAlternativePaths = false,
  StorageStrategy<V>? vertexStrategy,
}) sync* {
  edgeCost = edgeCost ?? constantFunction2(1);
  vertexStrategy = vertexStrategy ?? StorageStrategy.defaultStrategy();

  final startList = startVertices.toList(growable: false);
  final states = vertexStrategy.createMap<AStarState<V>>();
  final queue = PriorityQueue<AStarState<V>>(stateCompare);
  for (final vertex in startList) {
    if (states.containsKey(vertex)) continue;
    final state = AStarState<V>(vertex: vertex, estimate: costEstimate(vertex));
    states[vertex] = state;
    queue.add(state);
  }

  while (queue.isNotEmpty) {
    final sourceState = queue.removeFirst();
    if (sourceState.isObsolete) continue;
    for (final target in successorsOf(sourceState.vertex)) {
      final value = edgeCost(sourceState.vertex, target);
      GraphError.checkPositiveEdgeValue(sourceState.vertex, target, value);
      final total = sourceState.total + value;
      final targetState = states[target];
      if (targetState == null || total < targetState.total) {
        targetState?.isObsolete = true;
        final estimate = total + costEstimate(target);
        final state = AStarState<V>(
          vertex: target,
          total: total,
          estimate: estimate,
        );
        state.predecessors.add((sourceState, value));
        states[target] = state;
        queue.add(state);
      } else if (total == targetState.total) {
        targetState.predecessors.add((sourceState, value));
      }
    }
    if (targetPredicate(sourceState.vertex)) {
      if (includeAlternativePaths) {
        yield* createAllShortestPaths(
          sourceState,
          startVertices: startList,
          vertexStrategy: vertexStrategy,
        );
      } else {
        yield createShortestPath(
          sourceState,
          startVertices: startList,
          vertexStrategy: vertexStrategy,
        );
      }
    }
  }
}

final class AStarState<V> implements SearchState<V, num> {
  new({required this.vertex, required this.estimate, this.total = 0});

  @override
  final V vertex;

  @override
  final List<(SearchState<V, num>, num)> predecessors = [];

  final num total;
  final num estimate;
  bool isObsolete = false;
}

int stateCompare<V>(AStarState<V> a, AStarState<V> b) =>
    a.estimate.compareTo(b.estimate);
