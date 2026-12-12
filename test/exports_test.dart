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
  Set<LibraryMirror>? visited,
]) {
  visited ??= {};
  if (!visited.add(library)) return {};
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
    var exported = exportedNames(target, visited);
    for (final combinator in dependency.combinators) {
      final identifiers = combinator.identifiers
          .map(MirrorSystem.getName)
          .toSet();
      if (combinator.isShow) {
        exported = exported.intersection(identifiers);
      } else if (combinator.isHide) {
        exported = exported.difference(identifiers);
      }
    }
    names.addAll(exported);
  }
  return names;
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
      check(moreNames).contains('DiffMatch');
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
