/// Abstract base class that every calculator operation must implement.
///
/// Binary operations (isUnary == false) receive two operands [a] and [b].
/// Unary operations (isUnary == true) receive only [a]; [b] is null.
abstract class CalculatorOperation {
  /// Short label displayed on the button (e.g. '+', '÷', '√'). Max 4 chars.
  String get symbol;

  /// Human-readable name for accessibility / tooltips (e.g. 'Add').
  String get label;

  /// True if the operation requires only the current display value.
  /// False if it requires a stored first operand AND the current display value.
  bool get isUnary;

  /// Perform the operation.
  ///
  /// [a] is the primary operand (always provided).
  /// [b] is the secondary operand (required for binary operations).
  ///
  /// Throws [CalculatorException] on domain errors (e.g. division by zero).
  double execute({required double a, double? b});
}
