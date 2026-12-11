/// @docImport 'unicode/unicode.dart';
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart' show immutable, nonVirtual;

import '../printer/to_string.dart';
import 'ascii/ascii.dart';
import 'ascii/digit.dart';
import 'ascii/letter.dart';
import 'ascii/letter_or_digit.dart';
import 'ascii/lower_case.dart';
import 'ascii/punctuation.dart';
import 'ascii/upper_case.dart';
import 'ascii/whitespace.dart';
import 'basic/range.dart';
import 'basic/single.dart';
import 'char_match.dart';
import 'custom/char_set.dart';
import 'custom/pattern.dart';
import 'operator/any.dart';
import 'operator/conjunctive.dart';
import 'operator/disjunctive.dart';
import 'operator/negate.dart';
import 'operator/none.dart';

/// Abstract character matcher function.
///
/// The [CharMatcher] is a boolean predicate on Unicode code-points. The
/// inclusion of a character can be determined by calling the char matcher with
/// the code-point as the function argument, for example:
///
/// ```dart
/// CharMatcher.whitespace().match(' '.runes.first); // true
/// CharMatcher.digit().match('a'.runes.first); // false
/// ```
///
/// A large collection of helper methods let you perform string operations on
/// the occurrences of the specified class of characters: trimming, collapsing,
/// replacing, removing, retaining, etc. For example:
///
/// ```dart
/// String withoutWhitespace = CharMatcher.whitespace().removeFrom(string);
/// String onlyDigits = CharMatcher.digit().retainFrom(string);
/// ```
@immutable
abstract class CharMatcher with ToStringPrinter implements Pattern {
  /// A matcher that accepts any character.
  const factory any() = AnyCharMatcher;

  /// A matcher that accepts no character.
  const factory none() = NoneCharMatcher;

  /// A matcher that accepts a single [character].
  ///
  /// The argument can be either given as a Unicode code-point or a string
  /// with a single Unicode character.
  factory isChar(Object character) =>
      SingleCharMatcher(_toCharCode(character, 'character'));

  /// A matcher that accepts a character range from [start] to [stop].
  ///
  /// The arguments can be either given as Unicode code-points or strings
  /// with a single Unicode character.
  factory inRange(Object start, Object stop) {
    final startCode = _toCharCode(start, 'start');
    final stopCode = _toCharCode(stop, 'stop');
    if (startCode > stopCode) {
      throw ArgumentError('Invalid range: $startCode-$stopCode');
    }
    return RangeCharMatcher(startCode, stopCode);
  }

  /// A matcher that accepts a set of characters.
  factory charSet(String chars) => fromCharSet(chars);

  /// A matcher that accepts a regular expression character class.
  ///
  /// Characters match themselves. A dash `-` between two characters matches
  /// the range of those characters. A caret `^` at the beginning negates the
  /// pattern. `-[pattern]` at the end of the pattern, subtracts the pattern
  /// within the square brackets.
  ///
  /// For example, the pattern `pattern('aou')` accepts the character 'a', 'o',
  /// or 'u', and fails for any other input. The `pattern('1-3')` accepts either
  /// '1', '2', or '3'; and fails for any other character. The `pattern('^aou')`
  /// accepts any character, but fails for the characters 'a', 'o', or 'u'. The
  /// `pattern('a-z-[aeiou]')` accepts lower-case letters, but fails for
  /// vowels.
  factory pattern(String pattern) => fromPattern(pattern);

  /// A matcher that accepts ASCII characters.
  const factory ascii() = AsciiCharMatcher;

  /// A matcher that accepts ASCII upper-case letters, see
  /// [UnicodeCharMatcher.letterUppercase] for the Unicode variant.
  const factory upperCaseLetter() = UpperCaseLetterCharMatcher;

  /// A matcher that accepts ASCII lower-case letters, see
  /// [UnicodeCharMatcher.letterLowercase] for the Unicode variant.
  const factory lowerCaseLetter() = LowerCaseLetterCharMatcher;

  /// A matcher that accepts ASCII letters, digits, or `_`.
  const factory letterOrDigit() = LetterOrDigitCharMatcher;

  /// A matcher that accepts ASCII letters, see
  /// [UnicodeCharMatcher.letter] for the Unicode variant.
  const factory letter() = LetterCharMatcher;

  /// A matcher that accepts ASCII digits, see
  /// [UnicodeCharMatcher.numberDecimalDigit] for the Unicode variant.
  const factory digit() = DigitCharMatcher;

  /// A matcher that accepts ASCII punctuation characters, see
  /// [UnicodeCharMatcher.punctuation] for the Unicode variant.
  const factory punctuation() = PunctuationCharMatcher;

  /// A matcher that accepts ASCII whitespace, see
  /// [UnicodeCharMatcher.whiteSpace] for the Unicode variant.
  const factory whitespace() = WhitespaceCharMatcher;

  /// Internal constructor.
  const new();

  /// Returns a matcher that matches any character not matched by this matcher.
  CharMatcher operator ~() => NegateCharMatcher(this);

  /// Returns a matcher that matches any character matched by either this
  /// matcher or [other].
  CharMatcher operator |(CharMatcher other) => switch (other) {
    AnyCharMatcher() => other,
    NoneCharMatcher() => this,
    DisjunctiveCharMatcher(matchers: final matchers) => DisjunctiveCharMatcher([
      this,
      ...matchers,
    ]),
    _ => DisjunctiveCharMatcher([this, other]),
  };

  /// Returns a matcher that matches any character matched by both this
  /// matcher and [other].
  CharMatcher operator &(CharMatcher other) => switch (other) {
    AnyCharMatcher() => this,
    NoneCharMatcher() => other,
    ConjunctiveCharMatcher(matchers: final matchers) => ConjunctiveCharMatcher([
      this,
      ...matchers,
    ]),
    _ => ConjunctiveCharMatcher([this, other]),
  };

  /// Determines if the given Unicode code-point [value] belongs to this
  /// character class.
  ///
  /// The behavior is undefined if the value is outside of the valid unicode
  /// code range.
  bool match(int value);

  /// Determines if the given Unicode code-point [value] belongs to this
  /// character class. See [match] for details.
  @nonVirtual
  bool call(int value) => match(value);

  /// Returns `true` if the [sequence] contains only matching characters.
  bool everyOf(String sequence) => sequence.runes.every(match);

  /// Returns `true` if the [sequence] contains at least one matching character.
  bool anyOf(String sequence) => sequence.runes.any(match);

  /// Returns `true` if the [sequence] contains no matching character.
  bool noneOf(String sequence) => sequence.runes.none(match);

  /// Returns the first matching index in [sequence] starting at [start]
  /// (inclusive). Returns `-1` if it could not be found.
  int firstIndexIn(String sequence, [int start = 0]) {
    if (_insideSplitSurrogate(sequence, start)) start++;
    final iterator = _runeIteratorAt(sequence, start);
    while (iterator.moveNext()) {
      if (match(iterator.current)) {
        return iterator.rawIndex;
      }
    }
    return -1;
  }

  /// Returns the first matching index in [sequence], searching backward
  /// starting at [start] (inclusive). Returns `-1` if it could not be found.
  int lastIndexIn(String sequence, [int? start]) {
    var index = sequence.length;
    if (start != null) {
      RangeError.checkValueInInterval(start, 0, sequence.length, 'start');
      if (start < sequence.length) {
        index = start + 1;
        if (_insideSplitSurrogate(sequence, index)) index++;
      }
    }
    final iterator = _runeIteratorAt(sequence, index);
    while (iterator.movePrevious()) {
      if (match(iterator.current)) {
        return iterator.rawIndex;
      }
    }
    return -1;
  }

  /// Counts the number of matches in [sequence].
  int countIn(String sequence) => sequence.runes.where(match).length;

  /// Replaces each group of consecutive matched characters in [sequence]
  /// with the specified [replacement].
  String collapseFrom(String sequence, String replacement) {
    final buffer = StringBuffer();
    var matching = false;
    for (final rune in sequence.runes) {
      if (match(rune)) {
        if (!matching) {
          buffer.write(replacement);
          matching = true;
        }
      } else {
        buffer.writeCharCode(rune);
        matching = false;
      }
    }
    return buffer.toString();
  }

  /// Replaces each matched character in [sequence] with the specified
  /// [replacement].
  String replaceFrom(String sequence, String replacement) {
    final buffer = StringBuffer();
    for (final rune in sequence.runes) {
      if (match(rune)) {
        buffer.write(replacement);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Removes all matched characters in [sequence].
  String removeFrom(String sequence) => (~this).retainFrom(sequence);

  /// Retains all matched characters in [sequence].
  String retainFrom(String sequence) =>
      String.fromCharCodes(sequence.runes.where(match));

  /// Removes leading and trailing matching characters in [sequence].
  String trimFrom(String sequence) =>
      trimTrailingFrom(trimLeadingFrom(sequence));

  /// Removes leading matching characters in [sequence].
  String trimLeadingFrom(String sequence) {
    if (sequence.isEmpty) return sequence;
    final iterator = _runeIteratorAt(sequence, 0);
    while (iterator.moveNext() && match(iterator.current)) {}
    return iterator.currentSize > 0
        ? sequence.substring(iterator.rawIndex)
        : '';
  }

  /// Removes trailing matching characters in [sequence].
  String trimTrailingFrom(String sequence) {
    if (sequence.isEmpty) return sequence;
    final iterator = _runeIteratorAt(sequence, sequence.length);
    while (iterator.movePrevious() && match(iterator.current)) {}
    return iterator.currentSize > 0
        ? sequence.substring(0, iterator.rawIndex + iterator.currentSize)
        : '';
  }

  /// Removes trailing matching characters in [sequence].
  @Deprecated('Use trimTrailingFrom instead')
  String trimTailingFrom(String sequence) => trimTrailingFrom(sequence);

  @override
  Iterable<Match> allMatches(String sequence, [int start = 0]) {
    RangeError.checkValueInInterval(start, 0, sequence.length, 'start');
    return _allMatches(sequence, start);
  }

  Iterable<Match> _allMatches(String sequence, int start) sync* {
    if (_insideSplitSurrogate(sequence, start)) start++;
    final iterator = _runeIteratorAt(sequence, start);
    while (iterator.moveNext()) {
      if (match(iterator.current)) {
        final matchStart = iterator.rawIndex;
        yield CharMatch(
          matchStart,
          matchStart + iterator.currentSize,
          sequence,
          this,
        );
      }
    }
  }

  @override
  Match? matchAsPrefix(String sequence, [int start = 0]) {
    if (_insideSplitSurrogate(sequence, start)) return null;
    final iterator = _runeIteratorAt(sequence, start);
    if (iterator.moveNext() && match(iterator.current)) {
      final start = iterator.rawIndex;
      return CharMatch(start, start + iterator.currentSize, sequence, this);
    }
    return null;
  }
}

// This will throw if the index points inside a surrogate pair, so check
// beforehand.
RuneIterator _runeIteratorAt(String sequence, int index) =>
    index == 0 ? RuneIterator(sequence) : RuneIterator.at(sequence, index);

// Tests if the code is a UTF-16 lead surrogate.
bool _isLeadSurrogate(int code) => (code & 0xFC00) == 0xD800;

// Tests if the code is a UTF-16 trail surrogate.
bool _isTrailSurrogate(int code) => (code & 0xFC00) == 0xDC00;

// Tests if the index is in the middle of a surrogate pair.
bool _insideSplitSurrogate(String sequence, int index) {
  if (index > 0 &&
      index < sequence.length &&
      _isLeadSurrogate(sequence.codeUnitAt(index - 1)) &&
      _isTrailSurrogate(sequence.codeUnitAt(index))) {
    return true;
  }
  return false;
}

int _toCharCode(Object value, String name) {
  if (value is num) {
    if (value.isFinite) return value.truncate();
    throw ArgumentError.value(value, name, 'Invalid unicode character');
  }
  final codePoint = value.toString().runes.singleOrNull;
  if (codePoint != null) return codePoint;
  throw ArgumentError.value(value, name, 'Invalid unicode character');
}
