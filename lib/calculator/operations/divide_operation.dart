import '../models/calculator_operation.dart';
import '../models/calculator_exception.dart';

/// Divides a by b: a ÷ b. Throws [CalculatorException] on division by zero.
final class DivideOperation implements CalculatorOperation {
  @override
  String get symbol => '÷';
  @override
  String get label => 'Divide';
  @override
  bool get isUnary => false;

  @override
  double execute({required double a, double? b}) {
    if (b == 0) throw const CalculatorException('Cannot divide by zero');
    return a / b!;
  }
}
