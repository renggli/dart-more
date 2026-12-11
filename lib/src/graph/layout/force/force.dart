import 'dart:math' as math;
import 'dart:typed_data';

import '../geometry.dart';
import '../graph_layout.dart';
import '../support/arc_placement.dart';
import 'barnes_hut.dart';
import 'force_config.dart';

/// Positions vertices using a physical simulation of spring attraction and electrical repulsion.
///
/// Supports exact `O(V^2)` simulation or Barnes-Hut `O(V log V)` approximation
/// for large graphs via [RepulsionMode.barnesHut].
///
/// ```dart
/// final graph = Graph<String, void>.undirected()
///   ..addEdge('A', 'B')
///   ..addEdge('B', 'C');
/// final result = graph.layout(const ForceLayout(seed: 42));
/// print(result.positions['A']);
/// ```
final class ForceLayout<V> extends GraphLayout<V> {
  /// Constructs a force-directed layout strategy.
  const new({
    this.config = const ForceConfig(),
    this.bounds = const LayoutRectangle(0, 0, 800, 600),
    this.pinned,
    this.initialPositions,
    this.seed,
    this.random,
    this.vertexDistance = 20.0,
  });

  /// Simulation parameters governing forces, cooling, and repulsion mode.
  final ForceConfig config;

  /// Bounding area guiding the simulation scale and gravity center.
  final LayoutRectangle bounds;

  /// Optional set of vertices whose positions remain fixed during simulation.
  final Set<V>? pinned;

  /// Optional initial positions for vertices.
  final Map<V, LayoutPoint>? initialPositions;

  /// Optional pseudo-random seed for deterministic simulation.
  final int? seed;

  /// Optional explicit random number generator.
  final math.Random? random;

  /// Spacing factor between vertices.
  final double vertexDistance;

  /// @nodoc
  @override
  LayoutResult<V> layoutComponent(LayoutInput<V> input) {
    final list = input.vertices;
    if (list.length == 1) {
      final v = list.first;
      final pos = initialPositions?[v] ?? bounds.center;
      return LayoutResult<V>(
        positions: {v: pos},
        vertexSizes: {v: input.sizeOf(v)},
      );
    }
    final n = list.length;
    final rng = random ?? (seed != null ? math.Random(seed) : math.Random(42));
    final (sizes, avgExtent) = input.computeExtents(list);
    final minStep = avgExtent + vertexDistance;

    final width = bounds.width > 0 ? bounds.width : 800.0;
    final height = bounds.height > 0 ? bounds.height : 600.0;
    final area = width * height;
    final k =
        config.optimalDistance ??
        math.max(minStep * 1.4, 0.75 * math.sqrt(area / n));
    final k2 = k * k;

    final posMap =
        input.vertexStrategy?.createMap<(double, double)>() ??
        <V, (double, double)>{};

    if (initialPositions != null) {
      for (final v in list) {
        final p = initialPositions![v];
        if (p != null) {
          posMap[v] = (p.x, p.y);
        }
      }
    }

    final missing = list.where((v) => !posMap.containsKey(v)).toList();
    if (missing.isNotEmpty) {
      final (seedPositions, _) = arcPlacement<V>(
        vertices: missing,
        sizeOf: input.sizeOf,
        radius: math.min(width, height) * 0.35,
        center: bounds.center,
        vertexDistance: vertexDistance,
      );
      for (final v in missing) {
        final p = seedPositions[v]!;
        final jx = (rng.nextDouble() - 0.5) * 5.0;
        final jy = (rng.nextDouble() - 0.5) * 5.0;
        posMap[v] = (p.x + jx, p.y + jy);
      }
    }

    final vertexIndex = input.vertexStrategy?.createMap<int>() ?? <V, int>{};
    for (var i = 0; i < n; i++) {
      vertexIndex[list[i]] = i;
    }
    final adj = List<List<int>>.generate(n, (_) => <int>[]);
    final weights = List<List<double>>.generate(n, (_) => <double>[]);

    for (var i = 0; i < n; i++) {
      final u = list[i];
      final seen = <int>{};
      for (final v in input.neighboursOf(u)) {
        final j = vertexIndex[v];
        if (j != null && j != i && seen.add(j)) {
          adj[i].add(j);
          weights[i].add(input.weightOf(u, v).toDouble());
        }
      }
    }

    final posX = Float64List(n);
    final posY = Float64List(n);
    final dispX = Float64List(n);
    final dispY = Float64List(n);

    for (var i = 0; i < n; i++) {
      final p = posMap[list[i]]!;
      posX[i] = p.$1;
      posY[i] = p.$2;
    }

    var temp = math.min(width, height) / 10.0;
    final initialTemp = temp;
    final cx = bounds.center.x;
    final cy = bounds.center.y;

    final useBarnesHut =
        config.repulsionMode == RepulsionMode.barnesHut ||
        (config.repulsionMode == RepulsionMode.exact && n > 200);

    for (var iter = 0; iter < config.iterations; iter++) {
      for (var i = 0; i < n; i++) {
        dispX[i] = (cx - posX[i]) * config.gravity;
        dispY[i] = (cy - posY[i]) * config.gravity;
      }

      // 1. Repulsive forces
      if (useBarnesHut) {
        final tree = Quadtree.build(posX, posY, n);
        for (var i = 0; i < n; i++) {
          tree.accumulateRepulsion(
            i,
            posX[i],
            posY[i],
            k2 * config.repulsionMultiplier,
            config.theta,
            dispX,
            dispY,
            rng,
          );
        }
      } else {
        final repK = k2 * config.repulsionMultiplier;
        for (var i = 0; i < n; i++) {
          final pxI = posX[i];
          final pyI = posY[i];
          for (var j = i + 1; j < n; j++) {
            final (dx, dy, dist) = distanceAndDelta(
              pxI,
              pyI,
              posX[j],
              posY[j],
              rng,
            );
            final force = repK / dist;
            final fx = (dx / dist) * force;
            final fy = (dy / dist) * force;

            dispX[i] += fx;
            dispY[i] += fy;
            dispX[j] -= fx;
            dispY[j] -= fy;
          }
        }
      }

      // 2. Attractive spring forces
      for (var i = 0; i < n; i++) {
        final pxI = posX[i];
        final pyI = posY[i];
        final neighbors = adj[i];
        final wList = weights[i];
        for (var idx = 0; idx < neighbors.length; idx++) {
          final j = neighbors[idx];
          if (i < j) {
            final dx = pxI - posX[j];
            final dy = pyI - posY[j];
            final dist = math.sqrt(dx * dx + dy * dy);
            if (dist > 0.01) {
              final w = wList[idx];
              final force =
                  ((dist * dist) / k) * config.attractionMultiplier * w;
              final fx = (dx / dist) * force;
              final fy = (dy / dist) * force;

              dispX[i] -= fx;
              dispY[i] -= fy;
              dispX[j] += fx;
              dispY[j] += fy;
            }
          }
        }
      }

      // 3. Position update clamped by temperature
      final marginX = math.min(20.0, bounds.width / 2.0);
      final marginY = math.min(20.0, bounds.height / 2.0);
      for (var i = 0; i < n; i++) {
        final v = list[i];
        if (pinned != null && pinned!.contains(v)) continue;

        final dx = dispX[i];
        final dy = dispY[i];
        final disp = math.sqrt(dx * dx + dy * dy);
        if (disp > 0.001) {
          final step = math.min(disp, temp);
          posX[i] += (dx / disp) * step;
          posY[i] += (dy / disp) * step;
        }
        if (marginX >= 0) {
          posX[i] = posX[i].clamp(bounds.minX + marginX, bounds.maxX - marginX);
        }
        if (marginY >= 0) {
          posY[i] = posY[i].clamp(bounds.minY + marginY, bounds.maxY - marginY);
        }
      }

      temp =
          initialTemp *
          math.pow(1.0 - (iter + 1) / config.iterations, config.coolingFactor);
    }

    final finalPositions = <V, LayoutPoint>{};
    for (var i = 0; i < n; i++) {
      finalPositions[list[i]] = LayoutPoint(posX[i], posY[i]);
    }

    return LayoutResult<V>(positions: finalPositions, vertexSizes: sizes);
  }
}
