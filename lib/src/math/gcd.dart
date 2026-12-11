/// Extension on [Iterable] of [int] providing [gcd].
extension GcdIntegerIterableExtension on Iterable<int> {
  /// {@template more.math.gcd_iterable}
  /// Returns greatest common divisor (GCD) of values in this [Iterable].
  /// This is the largest positive integer that divides all numbers.
  ///
  /// Throws a [StateError] if this [Iterable] is empty.
  /// {@endtemplate}
  int gcd() => reduce((a, b) => a.gcd(b)).abs();
}

/// Extension on [Iterable] of [BigInt] providing [gcd].
extension GcdBigIntIterableExtension on Iterable<BigInt> {
  /// {@macro more.math.gcd_iterable}
  BigInt gcd() => reduce((a, b) => a.gcd(b)).abs();
}
