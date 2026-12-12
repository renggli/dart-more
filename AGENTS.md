# Development Charter

## General Instructions

- When generating new Dart code, strictly follow the style conventions defined in [Effective Dart](https://dart.dev/effective-dart).
- Systematically prefer using `const` constructors and literals whenever possible to optimize runtime performance.
- Prefer using the Dart MCP tool instead of running commands manually.

## Comments, Documentation and Examples
  
- Use triple-slash (`///`) doc comments for all public members.
- Use square brackets (`[Name]`) to link to other members within doc comments. Use markdown sparingly.
- Do not use LaTeX formula syntax ($...$ or $$...$$) in doc comments or markdown documentation; Dartdoc does not support LaTeX rendering. Use plain text or Unicode (e.g., `O(n)`, `O(M^2)`, `<=`) instead.
- Start with a concise, single-sentence summary. If more detail is required, follow with a blank line and a deeper explanation (e.g., edge cases, parameters, error handling, ...).
- Include code examples for non-trivial public APIs. Ensure examples are well-formatted, accurate, and relevant. Verify that examples compile and produce the advertised output.

## Coding Style and Conventions

### Naming

- File names must use snake-case (e.g., `recipe_card.dart`).
- Class names, enums, and extensions must use upper camel-case (e.g., `RecipeCard`).
- Private class members, variables, and functions (visible only within the file) must be prefixed with an underscore `_`.

### Imports

- Adhere to the `directives_ordering` linter rule: `dart:` imports first, then `package:` imports, then relative imports.
- Within `lib/`, prefer relative imports (e.g., `import 'src/utils.dart';`) over package imports.
- Never import top-level export/barrel files (`lib/*.dart` or `package:more/*.dart`) from within `lib/src/`. Always import specific implementation files in `lib/src/` directly.

### Code Quality

- The code must be auto-formatted (run `dart format .`).
- The code must be free of linter warnings (run `dart analyze` and `dart fix --apply`).
- Embrace strict null safety. Avoid using the non-null assertion operator (`!`) or `dynamic` types, if possible.
- Prefer named record fields over positional records (e.g., `({int min, int max})` instead of `(int, int)`).

## Logic and Patterns

### Asynchrony

- Prefer `async` / `await` syntax over chaining `Future.then`, `Future.catchError`, ...
- Always return `Future<void>` instead of `void` for asynchronous functions.

### Error Handling

- Throw specific exceptions (e.g., `ArgumentError`, `StateError`, `FormatException`) rather than generic `Exception`.
- Catch specific exceptions. Avoid generic `catch (e)` unless you are logging the error or rethrowing it.

## Architecture

- Keep the root `lib/` directory clean. Root files (`lib/*.dart`) are pure public API export facades and the umbrella `lib/more.dart`. Do not put implementation logic in root `lib/*.dart`.
- Place implementation details in `lib/src/<library>/`. Users of the package should not import files from `lib/src/` directly.
- Nothing must depend on the umbrella library `lib/more.dart`.
- The sub-library dependency graph (the dependencies between `lib/src/<library>/` directories) must form a strict Directed Acyclic Graph (DAG) with zero cycles.
- Place cross-cutting utilities without domain coupling in `lib/src/shared/` to prevent circular dependencies between sub-libraries.
- Avoid hyper-fragmenting tightly coupled classes into single-class micro-files (e.g., base classes and private or factory subclasses should be co-located in the same file).
- Verify dependency structure by running `dart test test/deps_test.dart`.
- Avoid introducing new external dependencies in `pubspec.yaml` unless absolutely necessary and no alternative exists in the SDK. Justify any addition to the user.
- Graph algorithms in `lib/src/graph/algorithms/` must operate on arbitrary graph-like structures via minimal functional closures (e.g., `vertices`, `successorsOf`, `predecessorsOf`, `neighboursOf`, `vertexStrategy`), without directly depending on `Graph<V, E>`. It is fine to use `Edge`, `GraphPath`, and other helpers in graph algorithms, just not `Graph` itself (to keep them independent).
- `lib/src/graph/algorithms.dart` serves strictly as an adapter facade exposing `Graph` data to those standalone algorithm functions, containing zero domain or algorithmic logic itself. In `lib/src/graph/algorithms.dart`, do not use getters; even methods without parameters must be methods (e.g., `density()`, `degreeAssortativity()`), as getters make evolving the interface difficult if parameters are needed later.

## Testing

- All code must be accompanied by unit tests in the `test/` folder.
- The goal is to have meaningful unit test coverage near 100%.
- Structure the tests following the same folder structure as the code under test (e.g., `lib/src/foo/bar.dart` -> `test/foo/bar_test.dart`).
- Use the Dart `checks` framework (`package:checks` and `package:test/scaffolding.dart`) to assert expected behavior (e.g., `check(result).equals('expected')`, `check(list).isEmpty()`).
- Create reusable domain specific checks where it makes sense.
- Group tests by functionality using `group('description', () { ... })`. Avoid declaring a single top-level group in a file.
