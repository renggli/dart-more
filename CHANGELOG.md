# Changelog

## 5.0.0 (Unpublished)

- Graph library improvements and breaking changes:
  - Rename `Path` to `GraphPath` to avoid conflicting with `dart:ui` and Flutter's `Path`.
  - Export standalone `bipartiteColoring`, `dominatingSet`, `hits`, `katzCentrality`, `stoerWagnerMinCut`, and `tspHeuristic` algorithms.
  - Return a named record `({authorities, hubs})` from `hits()` and `Graph.hits()` instead of a positional record (update destructuring to `final (:authorities, :hubs) = graph.hits();`).
  - Decouple standalone `kruskalSpanningTree` and `primSpanningTree` from `Graph` to accept iterables/callbacks and return `List<Edge<V, E>>` (use `graph.spanningTree(...)` for `Graph` instances).
  - Fix edge cases across graph algorithms, layouts, traversals, Mermaid parsing/escaping, and custom `StorageStrategy` handling.
- Export `DateTimePrinterBuilder` and `DurationPrinterBuilder`, append `'Z'` for UTC values in `DateTimePrinter.iso8601()` (use `DateTimePrinter.dateTime()` to omit it), and place the leading `'-'` before `'P'` in `DurationPrinter.iso8601()`.
- Diff library improvements and breaking changes:
  - Rename `Match`, `Operation`, and `OperationType` to `DiffMatch`, `DiffOperation`, and `DiffOperationType` to resolve the symbol conflict with `dart:core`'s `Match` (and `package:web`'s `OperationType`).
  - Omit header lines in `ContextDiffer` and `UnifiedDiffer` when inputs have no differences, and fix `SequenceMatcher` aliasing and `quickRatio` bugs.
- Make `minSafeInteger` and `maxSafeInteger` `const` with exact 64-bit bounds on VM and IEEE-754 safe integer bounds on JavaScript.
- Widen `Comparable<Object?>` bounds across `comparator` and `interval` APIs, and cache `IntervalTree` bounds for faster queries.
- Interval library improvements and breaking changes:
  - Return `List<Interval<T>>` (disjoint set union) with an optional `adjacent` predicate from `Interval.union` (use `Interval.span` for the single-interval convex hull).
  - Export `IntervalIterableExtension` (`unionAll`, `intersectionAll`, `spanAll`, `differenceAll`) for multi-interval operations with optional `adjacent` predicates.
- Fix numerical stability, overflow, parsing, and IEEE-754 edge cases across `Fraction`, `Complex`, `Quaternion`, number printers, math, and temporal utilities.
- Fix edge cases and performance issues across `async`, `cache`, `char_matcher`, `collection`, `comparator`, `functional`, and `tuple` libraries.

## 4.10.0

- Dart 3.14 requirement.
- Add a graph layout engine (`Graph.layout` and `GraphLayout` strategies):
  - Force-directed (`ForceLayout` with Barnes–Hut support), stress-based (`StressLayout`), spectral (`SpectralLayout`), layered Sugiyama (`LayeredLayout`), tree (`TreeLayout`), radial (`RadialLayout`), circular (`CircularLayout`), shell (`ShellLayout`), grid (`GridLayout`), and random (`RandomLayout`) layouts.
  - Layout geometry types (`LayoutPoint`, `LayoutRectangle`, `LayoutSize`), orientations (`LayoutOrientation`), component packing (`packComponents`), overlap removal, and normalization.
- Expand the graph library:
  - Add `katzCentrality`, `hits` (HITS authorities and hubs), `dominatingSet`, `tspHeuristic`, and `bipartiteColoring` algorithms.
  - Expose shortest-path distance metrics (`eccentricity`, `diameter`, `radius`, `center`, `periphery`) directly on `Graph`.
  - Add `GraphFactory.grid` for 2D grid graphs.
  - Add Mermaid flowchart import and export (`GraphFactory.fromMermaid`, `Graph.toMermaid`).
  - Use the graph's default edge value as fallback weight/cost/capacity in weighted algorithms when no callback is provided.
- Add order-statistic B+Tree collections (`BTreeMap` and `BTreeSet`).
- Refactor `RTree` with linear (`RTree.linear`) and R*-tree (`RTree.rStar`) split algorithms alongside `RTree.guttman`, and introduce a typed `double`-based `Bounds` hierarchy.
- Collection API additions, bug fixes, and performance optimizations across `BTreeMap`, `BTreeSet`, `BiMap`, `BitList`, `DisjointSet`, `FenwickTree`, `Multimap`, `Multiset`, `OrderedList`, `RTree`, `SortedList`, `Trie`, and `TypeMap`:
  - Return live map views from `TypeMap.asMap()` and `Multiset.asMap()`, and add `TypeMap.removeInstance` and `TypeMap.clear`.
  - Export `DisjointSetNode` and `TrieGetParts`, and widen `Trie` part type bound to `Comparable<Object?>`.
  - Add `Bounds.unionArea` and `Bounds.intersectionArea`, enforce unmodifiable `ListBounds`, validate `RTree` parameters, and fix split/reinsert edge cases.
  - Fix custom-equality, identity copy, slack-bit, range validation, and view mutation bugs across `BiMap`, `BitList`, `DisjointSet`, `FenwickTree`, `Multimap`, `Multiset`, `OrderedList`, `SortedList`, and `Trie`, alongside word-level and bulk-operation optimizations.
- Add interactive web demos for the graph library and R-Tree spatial index.
- Add agent skills (`skills/more-use-*-library`) for all 14 public sub-libraries.

## 4.9.0

- Significant expansion of the graph library:
  - Add degree centrality (`degreeCentrality`, `inDegreeCentrality`, `outDegreeCentrality`), eigenvector centrality (`eigenvectorCentrality`), closeness centrality (`closenessCentrality`), betweenness centrality (`betweennessCentrality`), and PageRank (`pageRank`).
  - Add graph metrics: density (`density()`), clustering coefficient (`clusteringCoefficient`, `averageClusteringCoefficient`), transitivity (`transitivity`), and degree assortativity coefficient (`degreeAssortativity()`).
  - Add Hamiltonian path and circuit detection (`hasHamiltonianPath`, `hasHamiltonianCircuit`, `findHamiltonianPath`).
  - Add Eulerian path and circuit algorithms (`eulerianPath`, `eulerianCircuit`, `hasEulerianPath`, `hasEulerianCircuit`).
  - Add matching algorithms: Hopcroft–Karp unweighted bipartite matching (`bipartiteMatching`), Hungarian maximum-weight bipartite matching (`weightedBipartiteMatching`), and Edmonds' blossom maximum matching for general graphs (`maximumMatching`).
  - Add vertex cover and independent set algorithms: minimum vertex cover (`minimumVertexCover`, `approximateMinimumVertexCover`) and maximum independent set (`maximumIndependentSet`, `approximateMaximumIndependentSet`).
  - Add community detection and modularity: Newman–Girvan modularity (`modularity`), label propagation (`labelPropagationCommunities`), and Louvain modularity optimization (`louvainCommunities`).
  - Add Left–Right planarity testing (`isPlanar`).
  - Add articulation points, bridges, and biconnected components algorithms (`articulationPoints`, `bridges`, `biconnectedComponents`).
  - Add distance metrics to `FloydWarshall`: `eccentricity`, `diameter`, `radius`, `center`, `periphery`, and `averagePathLength`.
  - Add k-core decomposition (`kCore`, `coreNumbers`).
  - Add transitive closure (`transitiveClosure`) and transitive reduction (`transitiveReduction`).
  - Add vertex and edge connectivity algorithms (`vertexConnectivity`, `edgeConnectivity`).
  - Add VF2 graph and subgraph isomorphism algorithms (`isIsomorphicTo`, `findIsomorphisms`).
  - Add convenience query methods to `Graph`: `degreeOf`, `inDegreeOf`, `outDegreeOf`, `incidentEdgesOf`, `incomingEdgesOf`, `outgoingEdgesOf`, `hasVertex`, and `hasEdge`.
- Decouple `SortedList` and `OrderedList` into separate class hierarchies.
- Add bulk operations to `Cache`: `getAll`, `putAll`, and `invalidateAll`.
- Add `span` and `difference` operations to `Interval`.
- Add bitwise XOR operators (`xor`, `^`) to `BitList`.
- Add ergonomic helpers on `Optional` and `Either` (`filter`, `toNullable`, `fold`, `swap`).
- Top-level library export of `diff`, as well as `LeftEither`, `RightEither`, `PresentOptional`, and `AbsentOptional`.
- Deprecate misspelled variants `RTree.guttman` (replacing `guttmann`) and `CharMatcher.trimTrailingFrom` (replacing `trimTraillingFrom`).
- Align return types of `int.to`, `double.to`, and `chunkedWithPadding`.
- Performance optimizations: single-pass iteration in collection conversions and comparators, single-pass shifting in `OrderedList.insertAll`, and `Uint32List` specialization in `EulerPrimeSieve`.
- Numerous bug fixes, edge case handling, and argument validations across collections, math, number, printer, and temporal modules.

## 4.8.2

- Dart 3.13 requirement.
- Upgrade to Unicode 18.0.0 (thanks to <https://github.com/amake>).
- Add `OrderedList` circular buffer and make `SortedList` a subclass with binary search indexing and efficient batch removal.
- Add `Fraction.parse` factory constructor.
- Export `Multimap` and `FloydWarshall` in top-level library exports.
- Support subgraphs, clusters, and custom attributes in `Graph.toDot()`.
- Add reciprocal hyperbolic functions (`coth`, `sech`, `csch`, `acoth`, `asech`, `acsch`), degree/radian conversions (`toDegrees`, `toRadians`), and bit operations (`setBit`, `clearBit`, `toggleBit`) (thanks to <https://github.com/rrbharath>).
- Performance optimizations in diff formatting (`Differ`) and graph algorithms (`floydWarshallSearch`, `Graph.map`).
- Fixes and numerical edge cases across `Complex`, `Fraction`, `Quaternion`, hyperbolic, primality, factorial, and binomial functions.
- Fixes and optimizations across graph algorithms (`dinicMaxFlow`, `stoerWagnerMinCut`, `bronKerboschCliques`, `isBipartite`, `kruskalSpanningTree`, `bellmanFord`, `floydWarshall`).
- Improvements across collections, streams, and temporal utilities (`BitList`, `Multimap`, `RangeIterator`, `Stream.buffer`, `Stream.tap`, `DateTime.truncateTo`, `DateTime.periodical`).
- Export and group unicode block matchers under `UnicodeBlockCharMatcher`.
- Modernize test suite with `package:checks`.

## 4.7.0

- Upgrade to Unicode 17.0.0: <https://blog.unicode.org/2025/09/unicode-170-release-announcement.html>
- Add [Unicode Script](https://www.unicode.org/Public/17.0.0/ucd/Scripts.txt) property matchers (thanks to <https://github.com/amake>).
- Add `Collection`, an interface exposing the shared mutator operations of [List] and [Set].
- Add `DisjointSet`, a union-find data structure for tracking disjoint sets.
- Simplify graph constructors and fix directed edge equality.
- Add `Graph.vertexColoring` algorithm for graph coloring.

## 4.6.1

- Dart and Flutter 3.9 compatibility.
- Add `Graph.hasCycle` and `Graph.isBipartite` checks.
- Fix minor issues with `Complex` and `Quaternion` parsing.

## 4.6.0

- Dart 3.8 requirement and WASM support.
- Unicode string normalization.
- Add `unicode: true` option to `String.toList()`.
- Add `String.chunked` and `Characters.chunked`.
- New graph search algorithms: Bellman-Ford and Floyd-Warshall.

## 4.5.0

- Add `occurences` helper to `Iterable`and `SortedList`.
- More customization for number grouping in all numeric formatters.
- Split date-time formatters into configurable constructors for date and times.
- Deprecate some obscure and introduce more readable naming in `Multiset` and `Multimap`.
- Add the possibility to convert a lambda returning a `Comparable` to a `Comparator` with `delegateComparator`.
- Various improvements to graph search, strongly connected components, and find cliques algorithms.
- Various optimization, such as the decoding of unicode data.

## 4.4.0

- Add [Bidirectional Character Types](https://www.unicode.org/reports/tr9/#Table_Bidirectional_Character_Types) to `UnicodeCharMatcher` (thanks to <https://github.com/amake>).
- Remove no longer necessary JavaScript specific code.
- Optimize function types.

## 4.3.0

- Dart 3.4 requirement.
- Make `IntegerRange` and `DoubleRange` const constructable.
- Numerous improvements to the Graph library:
  - Add `Graph.where(edgePredicate)` for filtering by edge.
  - Add Prim's minimum spanning tree.
- Simplify the `Interval` implementation to only support closed intervals.
- Add a `Fenwick` and `Interval` trees.
- Minor bug-fixes.

## 4.2.0

- Improved `Iterable.index` to more common argument names, and support `step`.
- Add `also` scope operator, which significantly improves the possibility to write one-liners.
- Numerous improvements to the Graph library:
  - Various performance critical fixes, better use of priority queues.
  - Easy export to [GraphViz](https://graphviz.org/) with `Graph.toDot()`.
  - Add support for filtered vertex views with `Graph.where({Predicate<V> vertexPrediate})`.
  - Add support to copy graphs with `Graph.copy({bool empty})`.
  - Improve `toString` of `Graph`, `Edge` and `Path` classes.
  - Add the Stoer-Wagner min-cut algorithm.
- Numerous smaller improvements:
  - Add support for patterns in `String.removeSuffix`; and add `String.partition` and `String.lastPartition`.
  - Add support to compute `Iterable.minMax` in one pass, and `Iterable.gcd` and `Iterable.lcm`.
- Removed `Heap`: `PriorityQueue` from the Dart standard library provides the same functionality.
- Made the `SortedList` implement `PriorityQueue`.

## 4.1.0

- Add a port of Python's difflib.
- `CharMatcher` now works on all unicode code-points, correctly and efficiently matching unicode characters beyond UTF-16 bytes:
  - Add support for all [Unicode General Categories](https://www.unicode.org/reports/tr44/#General_Category_Values) and [Unicode Properties](https://www.unicode.org/reports/tr44/#Properties).
  - Add support for _Character Class Subtraction_ to `CharMatcher.pattern`.
  - For consistency `CharMatcher.whitespace()` is only matching ASCII whitespaces, to get the Unicode variant use `UnicodeCharMatcher.whiteSpace()`.
  - Add `CharMatcher.punctuation()` for ASCII punctuation characters.
- Various improvements to graph library:
  - Add support for unmodifiable graphs.
  - Add support to compute the max-flow.
  - Rename `GraphBuilder` with `GraphFactory`.
  - Replace `Graph.getEdges` with `Graph.getEdge`, add `Graph.putEdge`.
- Make object printer syntax to look like tuples, no need to have these weird curly braces anymore.
- Add `double.nextUp`, `double.nextDown`, `double.nextTowards(double)`, and `double.ulp`.
- Add growable flag to `SortedList` constructors.
- Add Farey sequence to `Fraction`.
- Improve documentation across many parts of the library.

## 4.0.0

- Dart 3.0 requirement.
- Removed deprecated code.
- Reimplement `Tuple` on top of records:
  - Replace types like `Tuple2<String, int>` with `(String, int)`.
  - Replace constructors like `Tuple2('hello', 42)` with `('hello', 42)`.
- Add `Iterable.pairwise` over the successive overlapping pairs.
- Add `Iterable.deepFlatten` over arbitrarily nested iterables.
- Add `product` and `zip` extensions on tuples of iterables.
- Add partial function evaluation, and currying extensions.

## 3.10.0

- Add a growable `BitList`, make it behave more like `List<bool>`.
- Optimize `BitList` operations: `fill`, `count`, and `indices`.
- Change return type of generic `throwFunction` to `Never`.
- Add graph algorithms and data structures.
- Add `Map.withDefault` providing a default value for non-existing keys.
- Add support to generate permutations with a specified length, as well as extensions to generate the previous and next permutation.

## 3.9.0

- Various extension to work with bits.
- Add iterator over `BitList.indices` that are true or false.
- Add experimental `RTree` implementation.
- Various optimizations and improvements to mathematical functions.
- Generalize the prime sieve implementation and add support for more efficient primality check and factorization.
- More efficient implementation of `repeat` for a single element.
- Make `Iterable.groupBy` and `Iterable.indexed` return instances of `MapEntry` for easier interoperability with `Map`.
- Fix various edge cases with `Range` iterables.
- Fix `Iterable.combinations` for empty iterables.
- Add `List` extensions `takeTo`, `skipTo`, `takeLast`, `takeLastTo`, `skipLast`, and `skipLastTo`.
- Add `Iterable` extension `count` and `powerSet`.
- Deprecate `Iterable.cycle` in favor of `Iterable.repeat`.
- Deprecated `naturalComparator` in favor of `naturalCompare` and `naturalComparable<T>`.
- Deprecate the iterable package, and integrate the extensions into the collection package.

## 3.8.0

- Add `String` extensions `take`, `takeTo`, `skip`, `skipTo`, `takeLast`, `takeLastTo`, `skipLast`, and `skipLastTo`.
- Create a new `temporal` package unifying all `DateTime` and `Duration` related extensions:
  - Moved `DateTime.periodical` and `DateTime.truncate` to the new page, deprecated the old code.
  - Add various convenience accessors to `DateTime`: `isLeapYear`, `daysInYear`, `daysInMonth`, `weeksInYear`, `quarter`, `weekYear`, `weekNumber`, `dayOfYear`, and `hour12`.
  - Add ability to convert `Duration` objects to one or more (fractional) `TimeUnit`s.
- Countless improvements and extensions to the `printer` package:
  - Add `DateTimePrinter` to print date and time objects.
  - Add `OrdinalNumberPrinter` to print ordinal numbers: 1st, 2nd, 3rd, 4th, ...
  - Add `Printer.switcher` to use different printers based on conditions.
  - Add `Printer.where` to condition the printing on the printed object.
  - Add `Printer` support for `take`, `skip`, `takeLast` and `skipLast`.
  - Add `Printer` support for `truncateRight`, `truncateLeft`, and `truncateCenter` to also operate on word and sentence boundaries. Include the ellipsis in the width constraint.
  - Deprecated `Printer.map`, and replace with more common and intention revealing `Printer.onResultOf`.
- Implement the functionality of `Ordering` as static extensions methods on `Comparator` functions:
  - Add `Comparator.binarySearchLower` and `Comparator.binarySearchUpper` to return a lower/upper insertion index.
  - Add `Comparator.largest` and `Comparator.smallest` to return the top/bottom-k elements.
  - Deprecate the `Ordering` class and package.
- Create `Interval` to encapsulate bounded/unbounded and open/closed intervals across arbitrary `Comparable` objects.
  - Add the ability to measure the length of `Interval<int>.toIntLength()` and `Interval<num>.toDoubleLength()`.
  - Add ability to convert `Interval<DateTime>` to a `Duration`.
- Added `SortedList` collection type.
- Add `CompareOperators` mixin to provide operators given a `compareTo` method.

## 3.7.0

- Add `closeTo` extension to all numbers.
- Make `Fraction` support non-finite numbers.

## 3.6.0

- Dart 2.17 requirement.
- Add a max-heap collection type.
- Add predicates for the ordering type.
- Add interval data structure with open, closed, and infinite endpoints.

## 3.5.0

- Dart 2.16 requirement.
- Avoid dynamic calls.
- Better print strings across the library.

## 3.4.0

- Remove deprecated `hashAll` and `hash1`, `hash2`, `hash3`, ... methods.
- Add `ObjectPrinter.addValue` for more dynamic object printing.
- Add `ToStringPrinter` mixin for simpler use of `ObjectPrinter`.
- Add `Stream.window` along the existing `Iterable.window` extension (thanks to <https://github.com/pihentagy>).
- Various cleanups and better test coverage.

## 3.3.0

- Dart 2.14 requirement.
- Added `indent`/`dedent` and `wrap`/`unwrap` to `String`.
- Deprecated `hashAll` and `hash1`, `hash2`, `hash3`, ... methods, since this is now supported through the core library on `Object`.

## 3.2.0

- Make `Printer` significantly faster by reusing a single `StringBuffer` instance where possible.
- Make `Printer` strongly typed, which unfortunately comes with some required API changes:
  - Number printers do no longer support `BigInt`.
  - Number printers are directly instantiated, instead of using a factory on Printer.
- Improved the `Printer` library in various ways:
  - Renamed `undefined` to the more intention revealing `ifNull`.
  - Added `ifEmpty` to print something specific for empty `Iterables`.
  - Added `map` and `cast` printers for more flexible printing.
  - Add initial version of the `ObjectPrinter`.

## 3.1.0

- Dart 2.13 requirement.
- Add `Optional` and `Either` type.
- Add `TypeMap` that maps Dart types to an instance.
- Add various kinds of function types and function factories:
  callback function types,
  constant functions,
  empty functions,
  identity functions,
  mapping function types,
  predicate function types, and
  throwing functions.
- Add `String.convertFirstCharacters()` and `String.convertLastCharacters()`.
- Add `String.toUpperCaseFirstCharacter()` and `String.toLowerCaseFirstCharacter()`.

## 3.0.0

- Dart 2.12 requirement and null-safety.
- Use `package:clock` and `package:fake_async` across the board.
- Add `BigIntRange` and optimize iteration of `IntegerRange`.
- Optimize the implementation of `ExpiryCache`.
- Fix `maxAge` of the `Stream.buffer` operator.
- Add `Fraction.sign` and `Complex.sign`.
- Add `IterablePrinter` to print lists.
- Relax the type constraints on `Ordering.natural`.
- `CharMatcher` is now a `Pattern`.
- Introduce `package:more/feature.dart` to provide information about the runtime environment.
- Add `Trie` (prefix tree) collection type.
- Add `Ordering.percentile`.
- Add `Iterable.toMap`, `Iterable.atRandom`, `Iterable.min`, `Iterable.max` and `Iterable.percentile`.
- Optimize `Range` object creation and error reporting, and add `Iterable.indices`.
- Add converters `toBiMap`, `toListMultimap`, and `toSetMultimap`.
- Add `String.removePrefix` and `String.removeSuffix`.
- Add `List.rotate` and `Queue.rotate`.

## 2.8.0

- Dart 2.9 compatibility and requirement (in preparation of null-safety).
- Remove `Iterable.concat()` in favor of `Iterable.flatten()`.
- Split `Iterable.zip()` into `Interable.zip()`, `Iterable.zipPartial()` and `Iterable.zipPartialWith()`.
- Fix a bug in `Ordering.nullsFirst` and `Ordering.nullsLast`.
- Fix a race condition in cache value resolution.
- Fix a rounding bug of numeric formats with precision 0.
- Add human number printer (1 kilo, 1 mega, ...).
- Add a map function to `Tuple` classes.

## 2.7.0

- Add `separatedBy`, `flatMap` and `flatten` function on `Iterable`.
- Cleanup `printer` package and improve documentation.

## 2.6.0

- Add `repeat` function on `Iterable`.
- Improved documentation.

## 2.5.0

- Printer package correctly trims, pads and separates unicode strings now.
- Updated class documentation regarding UTF-16 representation vs unicode strings.

## 2.4.0

- Add in-place logical operators to `BitList`.
- Optimize `CharMatcher` with lookup tables.
- Improved documentation.

## 2.3.0

- Add `ListMultimap` and `SetMultimap`.
- Mark `CharMatcher`, `Cache` and `Ordering` as immutable.
- Improve documentation, which still included pre Dart 2.0 examples.
- Add extension methods to convert `Comparator` to `Ordering`.

## 2.2.0

- Made `truncateToPeriod` and `periodical` extension methods of `DateTime`.
- Add extension methods to convert
  - a `Map<K, V>` to a `BiMap<K, V>`,
  - an `Iterable<bool>` to a `BitList`, and
  - an `Iterable<T>` to a `Multiset<T>`.

## 2.1.0

- Cleanup `Tuple` class to be more readable and better typed.

## 2.0.0

- Dart 2.7 compatibility and requirement.
- Cleaned up deprecated code.
- Iterables
  - Converted most helpers to extension methods.
  - Removed `fold` and `fib`, as they are not generally useful.
  - Moved `digits` to `package:more/math`.
- Collections
  - Add extension method to `int` and `double` to create ranges, i.e. `0.to(20)`.
  - Move the string lists to `String.toList()` extension method.
- Math
  - Move all numerical operators to `num`, `ìnt` and/or `BigInt` (new).

## 1.18.0

- Dart 2.4 compatibility and requirement.
- Add a tuple data type.

## 1.17.0

- Dart 2.3 compatibility and requirement.
- Various code improvements and optimizations.

## 1.16.0

- Dart 2.2 compatibility and requirement.

## 1.15.0

- Deprecated `package:more/int_math` package, and moved all not-deprecated code to `package:more/math.dart`.
- Add 'polyfills' for hyperbolic functions to the math package.
- Add functionality for combining hash codes.

## 1.14.0

- Quaternion numbers.

## 1.13.0

- Rename `Range.stop` to `Range.end` to be consistent with Dart naming conventions.
- Rename `partition` to `chunked` to be more consistent with Dart nomenclature.
- Add the `zip` iterable.

## 1.12.0

- Add the number package.
  - Move `Fraction` class into this package.
  - Add support for `Complex` numbers.
- Add the `groupBy` iterable.

## 1.11.0

- Add the printer package.

## 1.10.0

- Drop Dart 1.0 compatibility.

## 1.9.0

- Dart 2.0 strong-mode compatibility required the following breaking changes:
  - Replace callers of `range()` with either `IntegerRange()` or `DoubleRange()`.
  - Removed padding argument from `partition()`. To migrate replace broken
    calls-sites with `partitionWithPadding()`.

## 1.8.1

- Removed empty(), emptyIterator(), emptyIterable() since these are part of the core library now.
- Add periodic iterable tools (monthly, weekly, daily, hourly, ...).

## 1.8.0

- Ordering.reversed, Ordering.nullsFirst, Ordering.nullsLast, and Ordering.lexicographical
  are now properties for consistency with the Iterable protocol.
- Various optimization and improvements on the Range class.

## 1.7.2

- Cleanup after micro library migration.
- Move to the latest Dart provided mixins.

## 1.7.1

- Cleanup after micro library migration.
- Address linter warnings.
- Better test coverage.

## 1.7.0

- Migrate to micro libraries.
- Add caching library.

## 1.6.0

- Use generic method syntax.

## 1.5.3

- Fix pubspec SDK constraints.

## 1.5.2

- Fix linter warnings.
- Improve documentation.

## 1.5.1

- Strong compiler compliant.

## 1.5.0

- Fix various typos and linter issues.
- Reformat documentation.

## 1.4.0

- Migrate to Travis.
