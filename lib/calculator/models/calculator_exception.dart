/// Domain exception thrown by [CalculatorOperation.execute] for invalid inputs.
///
/// Consumers should catch this specifically rather than the generic [Exception].
class CalculatorException implements Exception {
  /// Human-readable description of the error (e.g. 'Cannot divide by zero').
  final String message;

  const CalculatorException(this.message);

  @override
  String toString() => 'CalculatorException: $message';
}
