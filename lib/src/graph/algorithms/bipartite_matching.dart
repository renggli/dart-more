import 'dart:collection';

import '../strategy.dart';

/// Internal helper to 2-color an undirected bipartite graph.
/// Returns a map of vertex to boolean partition, or throws [ArgumentError] if
/// not bipartite.
Map<V, bool> _twoColor<V>({
  required Iterable<V> vertices,
  required Iterable<V> Function(V vertex) neighboursOf,
  required StorageStrategy<V> vertexStrategy,
}) {
  final colors = vertexStrategy.createMap<bool>();
  final queueColor = <V>[];
  for (final vertex in vertices) {
    if (colors.containsKey(vertex)) continue;
    colors[vertex] = true;
    queueColor.add(vertex);
    while (queueColor.isNotEmpty) {
      final u = queueColor.removeLast();
      final colorU = colors[u]!;
      for (final v in neighboursOf(u)) {
        if (colors.containsKey(v)) {
          if (colors[v] == colorU) {
            throw ArgumentError('Graph is not bipartite');
          }
        } else {
          colors[v] = !colorU;
          queueColor.add(v);
        }
      }
    }
  }
  return colors;
}

/// {@template more.graph.bipartite_matching}
/// Computes the maximum bipartite matching of an undirected bipartite graph
/// using the Hopcroft–Karp algorithm (O(E * sqrt(V))).
///
/// Returns a map representing matched pairs (each matched edge appears as
/// `u -> v` and `v -> u`).
/// {@endtemplate}
///
/// Throws [ArgumentError] if the graph is not bipartite.
Map<V, V> bipartiteMatching<V>({
  required Iterable<V> vertices,
  required Iterable<V> Function(V vertex) neighboursOf,
  StorageStrategy<V>? vertexStrategy,
}) {
  vertexStrategy ??= StorageStrategy.defaultStrategy();
  final colors = _twoColor<V>(
    vertices: vertices,
    neighboursOf: neighboursOf,
    vertexStrategy: vertexStrategy,
  );

  final partU = <V>[];
  for (final v in vertices) {
    if (colors[v] == true) partU.add(v);
  }

  final pairU = vertexStrategy.createMap<V?>();
  final pairV = vertexStrategy.createMap<V?>();
  final dist = vertexStrategy.createMap<int>();

  for (final v in vertices) {
    if (colors[v] == true) {
      pairU[v] = null;
    } else {
      pairV[v] = null;
    }
  }

  bool bfs() {
    final queue = Queue<V>();
    for (final u in partU) {
      if (pairU[u] == null) {
        dist[u] = 0;
        queue.add(u);
      } else {
        dist[u] = -1;
      }
    }

    var foundAugmenting = false;
    while (queue.isNotEmpty) {
      final u = queue.removeFirst();
      for (final v in neighboursOf(u)) {
        final nextU = pairV[v];
        if (nextU == null) {
          foundAugmenting = true;
        } else if (dist[nextU]! < 0) {
          dist[nextU] = dist[u]! + 1;
          queue.add(nextU);
        }
      }
    }
    return foundAugmenting;
  }

  // Iterative depth-first search to avoid stack overflows on deep graphs.
  bool dfs(V root) {
    final stack = <({V u, Iterator<V> iter, V? activeV})>[
      (u: root, iter: neighboursOf(root).iterator, activeV: null),
    ];
    while (stack.isNotEmpty) {
      final (u: u, iter: iter, activeV: _) = stack.last;
      if (iter.moveNext()) {
        final v = iter.current;
        final nextU = pairV[v];
        if (nextU == null) {
          pairU[u] = v;
          pairV[v] = u;
          stack.removeLast();
          while (stack.isNotEmpty) {
            final (u: prevU, iter: _, activeV: prevV) = stack.removeLast();
            pairU[prevU] = prevV;
            pairV[prevV as V] = prevU;
          }
          return true;
        } else if (dist[nextU] == dist[u]! + 1) {
          stack[stack.length - 1] = (u: u, iter: iter, activeV: v);
          stack.add((
            u: nextU,
            iter: neighboursOf(nextU).iterator,
            activeV: null,
          ));
        }
      } else {
        dist[u] = -1;
        stack.removeLast();
      }
    }
    return false;
  }

  while (bfs()) {
    for (final u in partU) {
      if (pairU[u] == null) {
        dfs(u);
      }
    }
  }

  final result = vertexStrategy.createMap<V>();
  for (final entry in pairU.entries) {
    final v = entry.value;
    if (v != null) {
      result[entry.key] = v;
    }
  }
  for (final entry in pairV.entries) {
    final u = entry.value;
    if (u != null) {
      result[entry.key] = u;
    }
  }

  return result;
}

/// Computes the minimum vertex cover of an undirected bipartite graph using
/// Kőnig's theorem.
///
/// Throws [ArgumentError] if the graph is not bipartite.
Set<V> bipartiteMinimumVertexCover<V>({
  required Iterable<V> vertices,
  required Iterable<V> Function(V vertex) neighboursOf,
  required StorageStrategy<V> vertexStrategy,
}) {
  final colors = _twoColor<V>(
    vertices: vertices,
    neighboursOf: neighboursOf,
    vertexStrategy: vertexStrategy,
  );
  final matching = bipartiteMatching<V>(
    vertices: vertices,
    neighboursOf: neighboursOf,
    vertexStrategy: vertexStrategy,
  );

  final visited = vertexStrategy.createSet();
  final queue = Queue<V>();

  for (final v in vertices) {
    if (colors[v] == true && !matching.containsKey(v)) {
      visited.add(v);
      queue.add(v);
    }
  }

  while (queue.isNotEmpty) {
    final u = queue.removeFirst();
    if (colors[u] == true) {
      for (final v in neighboursOf(u)) {
        if (!visited.contains(v) && matching[u] != v) {
          visited.add(v);
          queue.add(v);
        }
      }
    } else {
      final matchedU = matching[u];
      if (matchedU != null && !visited.contains(matchedU)) {
        visited.add(matchedU);
        queue.add(matchedU);
      }
    }
  }

  final cover = vertexStrategy.createSet();
  for (final v in vertices) {
    if (colors[v] == true && !visited.contains(v)) {
      cover.add(v);
    } else if (colors[v] == false && visited.contains(v)) {
      cover.add(v);
    }
  }

  return cover;
}

/// {@template more.graph.weighted_bipartite_matching}
/// Computes the maximum weight bipartite matching of an undirected bipartite
/// graph.
///
/// If [maximumWeight] is `true`, finds a matching that maximizes total weight
/// (only edges that contribute positive gain are matched).
/// If [maximumWeight] is `false`, finds a matching that minimizes total weight
/// among maximum cardinality matchings.
///
/// Returns a map representing matched pairs (each matched edge appears as
/// `u -> v` and `v -> u`).
/// {@endtemplate}
///
/// Throws [ArgumentError] if the graph is not bipartite.
Map<V, V> weightedBipartiteMatching<V>({
  required Iterable<V> vertices,
  required Iterable<V> Function(V vertex) neighboursOf,
  required num Function(V source, V target) edgeWeight,
  bool maximumWeight = true,
  StorageStrategy<V>? vertexStrategy,
}) {
  vertexStrategy ??= StorageStrategy.defaultStrategy();
  final colors = _twoColor<V>(
    vertices: vertices,
    neighboursOf: neighboursOf,
    vertexStrategy: vertexStrategy,
  );

  var partU = <V>[];
  var partW = <V>[];
  for (final v in vertices) {
    if (colors[v] == true) {
      partU.add(v);
    } else {
      partW.add(v);
    }
  }

  if (partU.isEmpty || partW.isEmpty) {
    return vertexStrategy.createMap<V>();
  }

  if (partU.length > partW.length) {
    final temp = partU;
    partU = partW;
    partW = temp;
  }

  final nU = partU.length;
  final nW = partW.length;

  final indexW = vertexStrategy.createMap<int>();
  for (var j = 0; j < nW; j++) {
    indexW[partW[j]] = j;
  }

  final adj = List<List<(int, double)>>.generate(nU, (_) => <(int, double)>[]);
  var minW = double.infinity;
  var maxW = double.negativeInfinity;
  var edgeCount = 0;
  for (var i = 0; i < nU; i++) {
    final u = partU[i];
    for (final w in neighboursOf(u)) {
      final j = indexW[w];
      if (j != null) {
        final weight = edgeWeight(u, w).toDouble();
        adj[i].add((j, weight));
        if (weight < minW) minW = weight;
        if (weight > maxW) maxW = weight;
        edgeCount++;
      }
    }
  }

  if (edgeCount == 0) {
    return vertexStrategy.createMap<V>();
  }

  if (!maximumWeight) {
    final offset = nU * (maxW - minW) + 1.0;
    for (var i = 0; i < nU; i++) {
      final list = adj[i];
      for (var k = 0; k < list.length; k++) {
        final (j, weight) = list[k];
        list[k] = (j, (maxW - weight) + offset);
      }
    }
  }

  final pU = List<double>.filled(nU, 0.0);
  final pW = List<double>.filled(nW, 0.0);
  for (var i = 0; i < nU; i++) {
    var bestWeight = 0.0;
    for (final (_, weight) in adj[i]) {
      if (weight > bestWeight) bestWeight = weight;
    }
    pU[i] = bestWeight;
  }

  final matchU = List<int>.filled(nU, -1);
  final matchW = List<int>.filled(nW, -1);

  for (var startU = 0; startU < nU; startU++) {
    final dist = List<double>.filled(nW, double.infinity);
    final parent = List<int>.filled(nW, -1);
    final visitedW = List<bool>.filled(nW, false);
    final visitedU = List<bool>.filled(nU, false);
    final distU = List<double>.filled(nU, 0.0);

    var currU = startU;
    visitedU[currU] = true;
    distU[currU] = 0.0;
    var bestDummyU = startU;
    var bestDummyDist = pU[startU];

    var finalW = -1;
    var augmentedDummy = false;
    while (true) {
      final currentDistU = distU[currU];
      for (final (j, weight) in adj[currU]) {
        if (!visitedW[j]) {
          final slack = pU[currU] + pW[j] - weight;
          final newDist = currentDistU + (slack < 0.0 ? 0.0 : slack);
          if (newDist < dist[j]) {
            dist[j] = newDist;
            parent[j] = currU;
          }
        }
      }

      var bestJ = -1;
      var bestDist = double.infinity;
      for (var j = 0; j < nW; j++) {
        if (!visitedW[j] && dist[j] < bestDist) {
          bestDist = dist[j];
          bestJ = j;
        }
      }

      if (bestJ == -1 || bestDummyDist <= bestDist) {
        final d = bestDummyDist;
        for (var i = 0; i < nU; i++) {
          if (visitedU[i]) {
            pU[i] -= d - distU[i];
          }
        }
        for (var j = 0; j < nW; j++) {
          if (visitedW[j]) {
            pW[j] += d - dist[j];
          }
        }
        augmentedDummy = bestDummyU != startU;
        break;
      }

      visitedW[bestJ] = true;
      if (matchW[bestJ] == -1) {
        finalW = bestJ;
        break;
      }

      final nextU = matchW[bestJ];
      visitedU[nextU] = true;
      distU[nextU] = bestDist;
      final candidateDummyDist = bestDist + pU[nextU];
      if (candidateDummyDist < bestDummyDist) {
        bestDummyDist = candidateDummyDist;
        bestDummyU = nextU;
      }
      currU = nextU;
    }

    if (finalW != -1) {
      final d = dist[finalW];
      for (var i = 0; i < nU; i++) {
        if (visitedU[i]) {
          pU[i] -= d - distU[i];
        }
      }
      for (var j = 0; j < nW; j++) {
        if (visitedW[j]) {
          pW[j] += d - dist[j];
        }
      }

      var currW = finalW;
      while (currW != -1) {
        final u = parent[currW];
        final nextW = matchU[u];
        matchU[u] = currW;
        matchW[currW] = u;
        currW = nextW;
      }
    } else if (augmentedDummy) {
      var currW = matchU[bestDummyU];
      matchU[bestDummyU] = -1;
      while (currW != -1) {
        final u = parent[currW];
        final nextW = matchU[u];
        matchU[u] = currW;
        matchW[currW] = u;
        currW = nextW;
      }
    }
  }

  final result = vertexStrategy.createMap<V>();
  for (var i = 0; i < nU; i++) {
    final j = matchU[i];
    if (j != -1) {
      final u = partU[i];
      final w = partW[j];
      result[u] = w;
      result[w] = u;
    }
  }
  return result;
}
