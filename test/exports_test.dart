@TestOn('vm')
library;

// ignore: deprecated_member_use
import 'dart:mirrors';

import 'package:checks/checks.dart';
import 'package:more/more.dart';
import 'package:test/scaffolding.dart';

/// Collects all public top-level symbol names exported by [library].
Set<String> exportedNames(
  LibraryMirror library, [
  Map<LibraryMirror, Set<String>>? cache,
  Set<LibraryMirror>? active,
]) {
  cache ??= {};
  if (cache[library] case final cached?) return cached;
  active ??= {};
  if (!active.add(library)) return const {};
  final names = <String>{};
  for (final entry in library.declarations.entries) {
    if (!entry.value.isPrivate) {
      names.add(MirrorSystem.getName(entry.key));
    }
  }
  for (final dependency in library.libraryDependencies) {
    if (!dependency.isExport) continue;
    final target = dependency.targetLibrary;
    if (target == null) continue;
    var exported = exportedNames(target, cache, active);
    final shown = <String>{};
    final hidden = <String>{};
    for (final combinator in dependency.combinators) {
      final identifiers = combinator.identifiers.map(MirrorSystem.getName);
      if (combinator.isShow) {
        shown.addAll(identifiers);
      } else if (combinator.isHide) {
        hidden.addAll(identifiers);
      }
    }
    if (shown.isNotEmpty) {
      exported = exported.intersection(shown);
    }
    if (hidden.isNotEmpty) {
      exported = exported.difference(hidden);
    }
    names.addAll(exported);
  }
  active.remove(library);
  return cache[library] = names;
}

void main() {
  group('dart:core compatibility', () {
    test('Match from dart:core is not shadowed', () {
      final charMatch = const CharMatcher.digit().matchAsPrefix('1');
      final regExpMatch = RegExp('a').firstMatch('a');
      const diffMatch = DiffMatch(sourceStart: 0, targetStart: 0, length: 1);
      check<Match?>(charMatch)
          .isNotNull()
          .has('group(0)', (m) => m.group(0))
          .equals('1');
      check<Match?>(regExpMatch)
          .isNotNull()
          .has('group(0)', (m) => m.group(0))
          .equals('a');
      check(diffMatch.length).equals(1);
    });
  });

  group('SDK export collisions', () {
    const sdkLibraries = [
      'dart:core',
      'dart:async',
      'dart:collection',
      'dart:convert',
      'dart:io',
      'dart:isolate',
      'dart:math',
      'dart:typed_data',
    ];

    late final isolate = currentMirrorSystem().isolate;
    late final Set<String> moreNames;

    setUpAll(() async {
      final moreLibrary = await isolate.loadUri(
        Uri.parse('package:more/more.dart'),
      );
      moreNames = exportedNames(moreLibrary);
      check(moreNames)
        ..contains('DiffMatch')
        ..contains('GraphPath')
        ..not(.it()..contains('Path'));
    });

    for (final uri in sdkLibraries) {
      test('no overlap with $uri', () async {
        final sdkLibrary = await isolate.loadUri(Uri.parse(uri));
        final sdkNames = exportedNames(sdkLibrary);
        check(sdkNames).isNotEmpty;
        if (uri == 'dart:core') {
          check(sdkNames).contains('Match');
        }
        check(moreNames.intersection(sdkNames)).isEmpty;
      });
    }
  });
}
