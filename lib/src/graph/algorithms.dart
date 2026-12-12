import 'dart:math';

import 'package:collection/collection.dart';

import '../comparator/constructors/natural.dart';
import '../functional/types/constant.dart';
import '../functional/types/predicate.dart';
import 'algorithms/betweenness_centrality.dart' as betweenness_centrality;
import 'algorithms/biconnected.dart' as biconnected;
import 'algorithms/bipartite_check.dart' as bipartite_check;
import 'algorithms/bipartite_matching.dart' as bipartite_matching;
import 'algorithms/blossom_matching.dart' as blossom_matching;
import 'algorithms/bron_kerbosch_cliques.dart' as bron_kerbosch_cliques;
import 'algorithms/community.dart' as community;
import 'algorithms/connectivity.dart' as connectivity;
import 'algorithms/cycle_check.dart' as cycle_check;
import 'algorithms/dinic_max_flow.dart' as dinic_max_flow;
import 'algorithms/dominating_set.dart' as dominating_set;
import 'algorithms/eigenvector_centrality.dart' as eigenvector_centrality;
import 'algorithms/eulerian.dart' as eulerian;
import 'algorithms/hamiltonian.dart' as hamiltonian;
import 'algorithms/hits.dart' as hits_algorithm;
import 'algorithms/isomorphism.dart' as isomorphism;
import 'algorithms/k_core.dart' as k_core;
import 'algorithms/katz_centrality.dart' as katz_centrality;
import 'algorithms/kruskal_spanning_tree.dart' as kruskal_spanning_tree;
import 'algorithms/page_rank.dart' as page_rank;
import 'algorithms/planarity.dart' as planarity;
import 'algorithms/prim_spanning_tree.dart' as prim_spanning_tree;
import 'algorithms/search/a_star.dart' as a_star;
import 'algorithms/search/bellman_ford.dart' as bellman_ford;
import 'algorithms/search/dijkstra.dart' as dijkstra;
import 'algorithms/search/floyd_warshall.dart' as floyd_warshall;
import 'algorithms/stoer_wagner_min_cut.dart' as stoer_wagner_min_cut;
import 'algorithms/structural_metrics.dart' as structural_metrics;
import 'algorithms/tarjan_strongly_connected.dart' as tarjan_strongly_connected;
import 'algorithms/tsp.dart' as tsp;
import 'algorithms/vertex_coloring.dart' as vertex_coloring;
import 'algorithms/vertex_cover.dart' as vertex_cover;
import 'edge.dart';
import 'errors.dart';
import 'graph.dart';
import 'model/internal.dart';
import 'model/where.dart';
import 'path.dart';
import 'strategy.dart';

/// Extension on [Graph] providing access to graph algorithms.
extension AlgorithmsGraphExtension<V, E> on Graph<V, E> {
  /// Performs a search for the shortest path between [source] and [target].
  ///
  /// - [edgeCost] is a function that returns the cost to traverse an edge
  ///   between two vertices. If no function is provided, the numeric edge
  ///   value or a constant weight of _1_ is used.
  ///
  /// - [costEstimate] is a function that returns the remaining cost from the
  ///   provided vertex. If an estimate is provided a faster _A*-Search_ is
  ///   performed, otherwise a _Dijkstra Search_.
  ///
  GraphPath<V, num>? shortestPath(
    V source,
    V target, {
    num Function(V source, V target)? edgeCost,
    num Function(V vertex)? costEstimate,
    bool includeAlternativePaths = false,
    bool hasNegativeEdges = false,
    StorageStrategy<V>? vertexStrategy,
  }) => shortestPathAll(
    source,
    targetPredicate: (vertex) =>
        (vertexStrategy ?? this.vertexStrategy).equals(target, vertex),
    edgeCost: edgeCost ?? getDefaultEdgeValueOr(1),
    costEstimate: costEstimate,
    includeAlternativePaths: includeAlternativePaths,
    hasNegativeEdges: hasNegativeEdges,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  ).firstOrNull;

  /// Performs a search for the shortest paths starting at [source].
  ///
  /// - [targetPredicate] is a predicate function that decides if the target
  ///   vertex has been reached. If no predicate is provided, the shortest
  ///   paths to all reachable vertices are returned.
  ///
  /// - [edgeCost] is a function that returns the cost to traverse an edge
  ///   between two vertices. If no function is provided, the numeric edge
  ///   value or a constant weight of _1_ is used.
  ///
  /// - [costEstimate] is a function that returns the remaining cost from the
  ///   provided vertex. If an estimate is provided a faster _A*-Search_ is
  ///   performed, otherwise a _Dijkstra Search_.
  ///
  /// - If [hasNegativeEdges] is set to `true`, the slower Bellman–Ford
  ///   algorithm is used to compute the shortest path.
  ///
  /// - If [includeAlternativePaths] is set to `true`, multiple equal cost
  ///   paths to the same target are returned. The default is to not include
  ///   such alternatives.
  ///
  Iterable<GraphPath<V, num>> shortestPathAll(
    V source, {
    Predicate1<V>? targetPredicate,
    num Function(V source, V target)? edgeCost,
    num Function(V target)? costEstimate,
    bool includeAlternativePaths = false,
    bool hasNegativeEdges = false,
    StorageStrategy<V>? vertexStrategy,
  }) {
    if (costEstimate != null && hasNegativeEdges) {
      throw GraphError(
        costEstimate,
        'costEstimate',
        'A cost estimate cannot be provided together with negative edges',
      );
    }
    return hasNegativeEdges
        ? bellman_ford.bellmanFordSearch<V>(
            startVertices: [source],
            targetPredicate: targetPredicate ?? constantFunction1(true),
            successorsOf: successorsOf,
            edgeCost: edgeCost ?? getDefaultEdgeValueOr(1),
            includeAlternativePaths: includeAlternativePaths,
            vertexStrategy: vertexStrategy ?? this.vertexStrategy,
          )
        : costEstimate == null
        ? dijkstra.dijkstraSearch<V>(
            startVertices: [source],
            targetPredicate: targetPredicate ?? constantFunction1(true),
            successorsOf: successorsOf,
            edgeCost: edgeCost ?? getDefaultEdgeValueOr(1),
            includeAlternativePaths: includeAlternativePaths,
            vertexStrategy: vertexStrategy ?? this.vertexStrategy,
          )
        : a_star.aStarSearch<V>(
            startVertices: [source],
            targetPredicate: targetPredicate ?? constantFunction1(true),
            successorsOf: successorsOf,
            costEstimate: costEstimate,
            edgeCost: edgeCost ?? getDefaultEdgeValueOr(1),
            includeAlternativePaths: includeAlternativePaths,
            vertexStrategy: vertexStrategy ?? this.vertexStrategy,
          );
  }

  /// Computes all shortest paths between all pairs of vertices in a graph.
  ///
  /// - [edgeCost] is a function that returns the cost to traverse an edge
  ///   between two vertices. If no function is provided, the numeric edge
  ///   value or a constant weight of _1_ is used.
  ///
  floyd_warshall.FloydWarshall<V> allShortestPaths({
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => floyd_warshall.floydWarshallSearch(
    vertices: vertices,
    successorsOf: successorsOf,
    edgeCost: edgeCost ?? getDefaultEdgeValueOr(1),
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// Returns an object that can compute the maximum flow between different
  /// vertices of this graph using the Dinic max flow algorithm.
  ///
  /// - [edgeCapacity] is a function that returns the positive maximum capacity
  ///   between two vertices. If no function is provided, the numeric edge value
  ///   or a constant weight of _1_ is used.
  ///
  dinic_max_flow.DinicMaxFlow<V> maxFlow({
    num Function(V source, V target)? edgeCapacity,
    StorageStrategy<V>? vertexStrategy,
  }) => dinic_max_flow.DinicMaxFlow<V>(
    seedVertices: vertices,
    successorsOf: successorsOf,
    edgeCapacity: edgeCapacity ?? getDefaultEdgeValueOr(1),
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// Returns an object that computes the min-cut using the Stoer-Wagner
  /// algorithm.
  ///
  /// - [edgeWeight] is a function that returns the positive weight between two
  ///   edges. If no function is provided, the numeric edge value or a constant
  ///   weight of _1_ is used.
  ///
  StoerWagnerMinCut<V, E> minCut({
    num Function(V source, V target)? edgeWeight,
    StorageStrategy<V>? vertexStrategy,
  }) => StoerWagnerMinCut<V, E>(
    graph: this,
    edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// Returns the spanning tree of the graph.
  ///
  /// - [startVertex] is the root node of the new graph. If specified, Prim's
  ///   algorithm is returning the spanning tree starting at that vertex;
  ///   disconnected parts of the graph will be missing. Otherwise Kruskal's
  ///   algorithm is used, which always returns all vertices of the graph.
  ///
  /// - [edgeWeight] is a function that returns the weight between two edges. If
  ///   no function is provided, the numeric edge value or a constant weight of
  ///   _1_ is used.
  ///
  ///  - [weightComparator] is a function that compares two weights. If no
  ///    function is provided, the standard comparator is used yielding a
  ///    minimum spanning tree.
  ///
  Graph<V, E> spanningTree({
    V? startVertex,
    num Function(V source, V target)? edgeWeight,
    Comparator<num>? weightComparator,
    StorageStrategy<V>? vertexStrategy,
  }) {
    final strategy = vertexStrategy ?? this.vertexStrategy;
    final weightOf = edgeWeight ?? getDefaultEdgeValueOr(1);
    final comparator = weightComparator ?? naturalComparable<num>;
    final result = Graph<V, E>(
      isDirected: isDirected,
      vertexStrategy: strategy,
    );
    if (startVertex == null) {
      result.addVertices(vertices);
      for (final edge in kruskal_spanning_tree.kruskalSpanningTree<V, E>(
        vertices: vertices,
        edges: edges,
        edgeWeight: weightOf,
        weightComparator: comparator,
        vertexStrategy: strategy,
      )) {
        result.addEdge(edge.source, edge.target, value: edge.value);
      }
    } else if (vertices.contains(startVertex)) {
      result.addVertex(startVertex);
      for (final edge in prim_spanning_tree.primSpanningTree<V, E>(
        startVertex: startVertex,
        outgoingEdgesOf: outgoingEdgesOf,
        edgeWeight: weightOf,
        weightComparator: comparator,
        vertexStrategy: strategy,
      )) {
        result.addEdge(edge.source, edge.target, value: edge.value);
      }
    }
    return result;
  }

  /// {@macro more.graph.strongly_connected}
  Iterable<Set<V>> stronglyConnected({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkDirected(this);
    return tarjan_strongly_connected.tarjanStronglyConnected<V>(
      vertices,
      successorsOf: successorsOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.bron_kerbosch_cliques}
  Iterable<Set<V>> findCliques({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    return bron_kerbosch_cliques.bronKerboschCliques<V>(
      vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.vertex_coloring}
  Map<V, int> vertexColoring({StorageStrategy<V>? vertexStrategy}) =>
      vertex_coloring.vertexColoring<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.is_bipartite}
  bool isBipartite({StorageStrategy<V>? vertexStrategy}) =>
      bipartite_check.isBipartite<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.bipartite_coloring}
  Map<V, bool>? bipartiteColoring({StorageStrategy<V>? vertexStrategy}) =>
      bipartite_check.bipartiteColoring<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.has_cycle}
  bool hasCycle({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkDirected(this);
    return cycle_check.hasCycle<V>(
      vertices: vertices,
      successorsOf: successorsOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.has_eulerian_circuit}
  bool hasEulerianCircuit({StorageStrategy<V>? vertexStrategy}) =>
      eulerian.hasEulerianCircuit<V, E>(
        vertices: vertices,
        outgoingEdgesOf: outgoingEdgesOf,
        isDirected: isDirected,
        inDegreeOf: isDirected ? inDegreeOf : null,
        outDegreeOf: isDirected ? outDegreeOf : null,
        degreeOf: !isDirected ? degreeOf : null,
        containsEdge: containsEdge,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.has_eulerian_path}
  bool hasEulerianPath({StorageStrategy<V>? vertexStrategy}) =>
      eulerian.hasEulerianPath<V, E>(
        vertices: vertices,
        outgoingEdgesOf: outgoingEdgesOf,
        isDirected: isDirected,
        inDegreeOf: isDirected ? inDegreeOf : null,
        outDegreeOf: isDirected ? outDegreeOf : null,
        degreeOf: !isDirected ? degreeOf : null,
        containsEdge: containsEdge,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.find_eulerian_path}
  ///
  /// If [circuit] is `true`, only an Eulerian circuit is searched for.
  GraphPath<V, E>? findEulerianPath({
    bool circuit = false,
    StorageStrategy<V>? vertexStrategy,
  }) => eulerian.findEulerianPath<V, E>(
    vertices: vertices,
    outgoingEdgesOf: outgoingEdgesOf,
    isDirected: isDirected,
    inDegreeOf: isDirected ? inDegreeOf : null,
    outDegreeOf: isDirected ? outDegreeOf : null,
    degreeOf: !isDirected ? degreeOf : null,
    containsEdge: containsEdge,
    circuit: circuit,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.has_hamiltonian_circuit}
  bool hasHamiltonianCircuit({
    StorageStrategy<V>? vertexStrategy,
    int maxSteps = 50000,
  }) => hamiltonian.hasHamiltonianCircuit<V, E>(
    vertices: vertices,
    outgoingEdgesOf: outgoingEdgesOf,
    isDirected: isDirected,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    maxSteps: maxSteps,
  );

  /// {@macro more.graph.has_hamiltonian_path}
  bool hasHamiltonianPath({
    StorageStrategy<V>? vertexStrategy,
    int maxSteps = 50000,
  }) => hamiltonian.hasHamiltonianPath<V, E>(
    vertices: vertices,
    outgoingEdgesOf: outgoingEdgesOf,
    isDirected: isDirected,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    maxSteps: maxSteps,
  );

  /// {@macro more.graph.find_hamiltonian_path}
  ///
  /// If [circuit] is `true`, only a Hamiltonian circuit is searched for.
  GraphPath<V, E>? findHamiltonianPath({
    bool circuit = false,
    StorageStrategy<V>? vertexStrategy,
    int maxSteps = 50000,
  }) => hamiltonian.findHamiltonianPath<V, E>(
    vertices: vertices,
    outgoingEdgesOf: outgoingEdgesOf,
    isDirected: isDirected,
    circuit: circuit,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    maxSteps: maxSteps,
  );

  /// {@macro more.graph.articulation_points}
  Set<V> articulationPoints({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    return biconnected.articulationPoints<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// Returns the bridges (cut edges) of this undirected graph.
  Set<Edge<V, E>> bridges({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    final bridgePairs = biconnected.bridges<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
    final result = <Edge<V, E>>{};
    for (final (u, v) in bridgePairs) {
      final edge = getEdge(u, v);
      if (edge != null) result.add(edge);
    }
    return result;
  }

  /// Returns the biconnected components of this undirected graph.
  Iterable<Graph<V, E>> biconnectedComponents({
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    final strategy = vertexStrategy ?? this.vertexStrategy;
    final comps = biconnected.biconnectedComponents<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: strategy,
    );
    return comps.map((comp) {
      final sub = Graph<V, E>(isDirected: false, vertexStrategy: strategy);
      for (final v in comp.vertices) {
        sub.addVertex(v);
      }
      for (final (u, v) in comp.edges) {
        final edge = getEdge(u, v);
        sub.addEdge(u, v, value: edge?.value);
      }
      return sub;
    });
  }

  /// {@macro more.graph.density}
  double density() => structural_metrics.graphDensity<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    isDirected: isDirected,
  );

  /// {@macro more.graph.local_clustering_coefficient}
  double localClusteringCoefficient(
    V vertex, {
    StorageStrategy<V>? vertexStrategy,
  }) => structural_metrics.localClusteringCoefficient<V>(
    vertex,
    neighboursOf: neighboursOf,
    successorsOf: successorsOf,
    isDirected: isDirected,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.average_clustering_coefficient}
  double averageClusteringCoefficient({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.averageClusteringCoefficient<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        successorsOf: successorsOf,
        isDirected: isDirected,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.transitivity}
  double transitivity({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.graphTransitivity<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.degree_assortativity}
  double degreeAssortativity({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.degreeAssortativity<V>(
        vertices: vertices,
        successorsOf: successorsOf,
        predecessorsOf: predecessorsOf,
        isDirected: isDirected,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.degree_centrality}
  Map<V, double> degreeCentrality({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.degreeCentrality<V>(
        vertices: vertices,
        degreeOf: degreeOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// Computes the in-degree centrality of all vertices in this graph.
  Map<V, double> inDegreeCentrality({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.degreeCentrality<V>(
        vertices: vertices,
        degreeOf: inDegreeOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// Computes the out-degree centrality of all vertices in this graph.
  Map<V, double> outDegreeCentrality({StorageStrategy<V>? vertexStrategy}) =>
      structural_metrics.degreeCentrality<V>(
        vertices: vertices,
        degreeOf: outDegreeOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.betweenness_centrality}
  Map<V, double> betweennessCentrality({
    bool normalized = true,
    StorageStrategy<V>? vertexStrategy,
  }) => betweenness_centrality.betweennessCentrality<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    isDirected: isDirected,
    normalized: normalized,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.page_rank}
  Map<V, double> pageRank({
    double damping = 0.85,
    double tolerance = 1e-6,
    int maxIterations = 100,
    StorageStrategy<V>? vertexStrategy,
  }) => page_rank.pageRank<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    predecessorsOf: predecessorsOf,
    damping: damping,
    tolerance: tolerance,
    maxIterations: maxIterations,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// Computes the closeness centrality of all vertices in this graph.
  Map<V, double> closenessCentrality({
    bool normalized = true,
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) {
    final fw = allShortestPaths(
      edgeCost: edgeCost,
      vertexStrategy: vertexStrategy,
    );
    final strategy = vertexStrategy ?? this.vertexStrategy;
    final result = strategy.createMap<double>();
    for (final v in vertices) {
      result[v] = fw.closenessCentrality(v, normalized: normalized);
    }
    return result;
  }

  /// {@macro more.graph.eigenvector_centrality}
  Map<V, double> eigenvectorCentrality({
    num Function(V source, V target)? edgeWeight,
    int maxIterations = 100,
    double tolerance = 1e-6,
    StorageStrategy<V>? vertexStrategy,
  }) => eigenvector_centrality.eigenvectorCentrality<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    predecessorsOf: predecessorsOf,
    edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
    maxIterations: maxIterations,
    tolerance: tolerance,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.bipartite_matching}
  ///
  /// Throws a [GraphError] if this graph is directed or not bipartite.
  Map<V, V> bipartiteMatching({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    try {
      return bipartite_matching.bipartiteMatching<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );
    } on ArgumentError catch (e) {
      throw GraphError(this, 'graph', e.message);
    }
  }

  /// {@macro more.graph.weighted_bipartite_matching}
  ///
  /// - [edgeWeight] returns the weight of an edge between two vertices. If
  ///   omitted, the numeric edge value or a weight of `1` is used.
  ///
  /// Throws a [GraphError] if this graph is directed or not bipartite.
  Map<V, V> weightedBipartiteMatching({
    num Function(V source, V target)? edgeWeight,
    bool maximumWeight = true,
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    try {
      return bipartite_matching.weightedBipartiteMatching<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
        maximumWeight: maximumWeight,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );
    } on ArgumentError catch (e) {
      throw GraphError(this, 'graph', e.message);
    }
  }

  /// {@macro more.graph.maximum_matching}
  Map<V, V> maximumMatching({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    return blossom_matching.maximumMatching<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.minimum_vertex_cover}
  Set<V> minimumVertexCover({
    bool approximate = false,
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    return vertex_cover.minimumVertexCover<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      approximate: approximate,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.maximum_independent_set}
  Set<V> maximumIndependentSet({
    bool approximate = false,
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    return vertex_cover.maximumIndependentSet<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      approximate: approximate,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.core_numbers}
  Map<V, int> coreNumbers({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    return k_core.coreNumbers<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// Returns the k-core subgraph of this undirected graph.
  Graph<V, E> kCore(int k, {StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    final strategy = vertexStrategy ?? this.vertexStrategy;
    final coreVerts = k_core.kCoreVertices<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      k: k,
      vertexStrategy: strategy,
    );
    final sub = Graph<V, E>(isDirected: false, vertexStrategy: strategy);
    for (final v in coreVerts) {
      sub.addVertex(v);
    }
    for (final v in sub.vertices) {
      for (final edge in outgoingEdgesOf(v)) {
        if (sub.containsVertex(edge.target)) {
          sub.addEdge(edge.source, edge.target, value: edge.value);
        }
      }
    }
    return sub;
  }

  /// {@macro more.graph.edge_connectivity}
  int edgeConnectivity({
    V? source,
    V? target,
    StorageStrategy<V>? vertexStrategy,
  }) => connectivity.edgeConnectivity<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    containsEdge: containsEdge,
    isDirected: isDirected,
    source: source,
    target: target,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.vertex_connectivity}
  int vertexConnectivity({
    V? source,
    V? target,
    StorageStrategy<V>? vertexStrategy,
  }) => connectivity.vertexConnectivity<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    containsEdge: containsEdge,
    isDirected: isDirected,
    source: source,
    target: target,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.modularity}
  double modularity(
    Iterable<Set<V>> communities, {
    num Function(V source, V target)? edgeWeight,
    StorageStrategy<V>? vertexStrategy,
  }) => community.modularity<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    communities: communities,
    edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
    isDirected: isDirected,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.label_propagation_communities}
  Iterable<Set<V>> labelPropagationCommunities({
    num Function(V source, V target)? edgeWeight,
    int maxIterations = 100,
    Random? random,
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    return community.labelPropagationCommunities<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
      maxIterations: maxIterations,
      random: random,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.louvain_communities}
  Iterable<Set<V>> louvainCommunities({
    num Function(V source, V target)? edgeWeight,
    double resolution = 1.0,
    StorageStrategy<V>? vertexStrategy,
  }) {
    GraphError.checkNotDirected(this);
    return community.louvainCommunities<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      edgeWeight: edgeWeight ?? getDefaultEdgeValueOr(1),
      resolution: resolution,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// {@macro more.graph.is_planar}
  bool isPlanar({StorageStrategy<V>? vertexStrategy}) {
    GraphError.checkNotDirected(this);
    return planarity.isPlanar<V>(
      vertices: vertices,
      neighboursOf: neighboursOf,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }

  /// Checks if this graph is isomorphic to [other].
  bool isIsomorphicTo<W, F>(
    Graph<W, F> other, {
    bool Function(V targetVertex, W patternVertex)? vertexComparator,
    bool Function(E targetEdgeValue, F patternEdgeValue)? edgeComparator,
    StorageStrategy<V>? vertexStrategy,
    StorageStrategy<W>? otherStrategy,
  }) {
    if (isDirected != other.isDirected) return false;
    return isomorphism
        .findIsomorphisms<V, E, W, F>(
          targetVertices: vertices,
          patternVertices: other.vertices,
          targetSuccessorsOf: successorsOf,
          patternSuccessorsOf: other.successorsOf,
          targetPredecessorsOf: predecessorsOf,
          patternPredecessorsOf: other.predecessorsOf,
          targetEdgeCount: edges.length,
          patternEdgeCount: other.edges.length,
          isDirected: isDirected,
          subgraph: false,
          vertexComparator: vertexComparator,
          edgeComparator: edgeComparator,
          targetEdgeValue: (u, v) => getEdge(u, v)?.value,
          patternEdgeValue: (u, v) => other.getEdge(u, v)?.value,
          targetStrategy: vertexStrategy ?? this.vertexStrategy,
          patternStrategy: otherStrategy ?? other.vertexStrategy,
        )
        .isNotEmpty;
  }

  /// Finds all induced subgraph isomorphisms of [pattern] in this graph.
  Iterable<Map<W, V>> findSubgraphIsomorphisms<W, F>(
    Graph<W, F> pattern, {
    bool Function(V targetVertex, W patternVertex)? vertexComparator,
    bool Function(E targetEdgeValue, F patternEdgeValue)? edgeComparator,
    StorageStrategy<V>? vertexStrategy,
    StorageStrategy<W>? patternStrategy,
  }) {
    if (isDirected != pattern.isDirected) return const [];
    return isomorphism.findIsomorphisms<V, E, W, F>(
      targetVertices: vertices,
      patternVertices: pattern.vertices,
      targetSuccessorsOf: successorsOf,
      patternSuccessorsOf: pattern.successorsOf,
      targetPredecessorsOf: predecessorsOf,
      patternPredecessorsOf: pattern.predecessorsOf,
      targetEdgeCount: edges.length,
      patternEdgeCount: pattern.edges.length,
      isDirected: isDirected,
      subgraph: true,
      vertexComparator: vertexComparator,
      edgeComparator: edgeComparator,
      targetEdgeValue: (u, v) => getEdge(u, v)?.value,
      patternEdgeValue: (u, v) => pattern.getEdge(u, v)?.value,
      targetStrategy: vertexStrategy ?? this.vertexStrategy,
      patternStrategy: patternStrategy ?? pattern.vertexStrategy,
    );
  }

  /// Returns the eccentricity of [vertex], which is the maximum shortest-path
  /// distance from [vertex] to any other reachable vertex.
  num eccentricity(
    V vertex, {
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => allShortestPaths(
    edgeCost: edgeCost,
    vertexStrategy: vertexStrategy,
  ).eccentricity(vertex);

  /// Returns the diameter of this graph (maximum eccentricity).
  num diameter({
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => allShortestPaths(
    edgeCost: edgeCost,
    vertexStrategy: vertexStrategy,
  ).diameter;

  /// Returns the radius of this graph (minimum eccentricity).
  num radius({
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => allShortestPaths(
    edgeCost: edgeCost,
    vertexStrategy: vertexStrategy,
  ).radius;

  /// Returns the set of center vertices whose eccentricity equals the radius.
  Set<V> center({
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => allShortestPaths(
    edgeCost: edgeCost,
    vertexStrategy: vertexStrategy,
  ).center;

  /// Returns the set of periphery vertices whose eccentricity equals the diameter.
  Set<V> periphery({
    num Function(V source, V target)? edgeCost,
    StorageStrategy<V>? vertexStrategy,
  }) => allShortestPaths(
    edgeCost: edgeCost,
    vertexStrategy: vertexStrategy,
  ).periphery;

  /// {@macro more.graph.dominating_set}
  Set<V> dominatingSet({StorageStrategy<V>? vertexStrategy}) =>
      dominating_set.dominatingSet<V>(
        vertices: vertices,
        neighboursOf: neighboursOf,
        vertexStrategy: vertexStrategy ?? this.vertexStrategy,
      );

  /// {@macro more.graph.katz_centrality}
  Map<V, double> katzCentrality({
    double alpha = 0.1,
    double beta = 1.0,
    int maxIterations = 1000,
    double tolerance = 1e-6,
    StorageStrategy<V>? vertexStrategy,
  }) => katz_centrality.katzCentrality<V>(
    vertices: vertices,
    predecessorsOf: predecessorsOf,
    alpha: alpha,
    beta: beta,
    maxIterations: maxIterations,
    tolerance: tolerance,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.hits}
  ({Map<V, double> authorities, Map<V, double> hubs}) hits({
    int maxIterations = 100,
    double tolerance = 1e-6,
    StorageStrategy<V>? vertexStrategy,
  }) => hits_algorithm.hits<V>(
    vertices: vertices,
    successorsOf: successorsOf,
    predecessorsOf: predecessorsOf,
    maxIterations: maxIterations,
    tolerance: tolerance,
    vertexStrategy: vertexStrategy ?? this.vertexStrategy,
  );

  /// {@macro more.graph.tsp_heuristic}
  GraphPath<V, num>? tspHeuristic({
    num Function(V source, V target)? edgeCost,
    V? startVertex,
    StorageStrategy<V>? vertexStrategy,
  }) {
    final cost =
        edgeCost ??
        (source, target) {
          final edge = getEdge(source, target);
          if (edge == null) return double.infinity;
          final val = edge.value;
          return val is num ? val : 1;
        };
    return tsp.tspHeuristic<V>(
      vertices: vertices,
      edgeCost: cost,
      startVertex: startVertex,
      vertexStrategy: vertexStrategy ?? this.vertexStrategy,
    );
  }
}

/// Stoer–Wagner minimum cut result on a [Graph] in _O(V*E + V^2*log(V))_.
///
/// See https://en.wikipedia.org/wiki/Stoer%E2%80%93Wagner_algorithm.
class StoerWagnerMinCut<V, E> {
  /// Computes the minimum cut of an undirected [graph].
  new({
    required Graph<V, E> graph,
    num Function(V source, V target)? edgeWeight,
    StorageStrategy<V>? vertexStrategy,
  }) : this._(
         graph: graph,
         edgeWeight: edgeWeight ?? constantFunction2(1),
         vertexStrategy: vertexStrategy ?? graph.vertexStrategy,
       );

  new _({
    required this.graph,
    required this.edgeWeight,
    required this.vertexStrategy,
  }) {
    GraphError.checkNotDirected(graph);
    GraphError.checkVertexCount(graph, 2);
    final result = stoer_wagner_min_cut.stoerWagnerMinCut<V>(
      vertices: graph.vertices,
      neighboursOf: graph.neighboursOf,
      edgeWeight: edgeWeight,
      vertexStrategy: vertexStrategy,
    );
    _first = result.first;
    _second = result.second;
    weight = result.weight;
  }

  late final Set<V> _first;
  late final Set<V> _second;

  /// The underlying graph on which this cut was computed.
  final Graph<V, E> graph;

  /// The edge weight used to compute the cut.
  final num Function(V source, V target) edgeWeight;

  /// The vertex strategy to store vertices of type V.
  final StorageStrategy<V> vertexStrategy;

  /// Returns the weight of the cut vertices.
  late final num weight;

  /// Returns a list with the graphs on each side of the cut.
  late final List<Graph<V, E>> graphs = [
    graph.where(vertexPredicate: _first.contains),
    graph.where(vertexPredicate: _second.contains),
  ];

  /// Returns an iterable over the edges that are cut.
  ///
  /// Each undirected edge appears for each direction once, to de-duplicate
  /// use `minCut.edges.unique()`.
  late final List<Edge<V, E>> edges = graph.edges
      .where(
        (edge) => _first.contains(edge.source) != _first.contains(edge.target),
      )
      .toList();
}
