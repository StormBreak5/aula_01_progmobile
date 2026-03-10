/// Immutable value object that holds the result of a Bhaskara calculation.
final class BhaskaraResult {
  /// The discriminant: Δ = B² − 4AC.
  final double delta;

  /// First root: X' = (−B + √Δ) / 2A. Null when [hasRealRoots] is false.
  final double? x1;

  /// Second root: X″ = (−B − √Δ) / 2A. Null when [hasRealRoots] is false.
  final double? x2;

  /// True when Δ ≥ 0 (real roots exist).
  final bool hasRealRoots;

  const BhaskaraResult._({
    required this.delta,
    required this.x1,
    required this.x2,
    required this.hasRealRoots,
  });

  /// Creates a result with two real roots (Δ ≥ 0).
  const BhaskaraResult.withRoots({
    required double delta,
    required double x1,
    required double x2,
  }) : this._(delta: delta, x1: x1, x2: x2, hasRealRoots: true);

  /// Creates a result indicating no real roots (Δ < 0).
  const BhaskaraResult.noRoots({required double delta})
    : this._(delta: delta, x1: null, x2: null, hasRealRoots: false);
}
