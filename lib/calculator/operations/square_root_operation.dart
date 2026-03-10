import 'dart:math' as math;
import '../models/calculator_operation.dart';
import '../models/calculator_exception.dart';

/// Computes the square root of a. Throws [CalculatorException] for negative input.
final class SquareRootOperation implements CalculatorOperation {
  @override
  String get symbol => '√';
  @override
  String get label => 'Square Root';
  @override
  bool get isUnary => true;

  @override
  double execute({required double a, double? b}) {
    if (a < 0) {
      throw const CalculatorException(
        'Cannot take square root of a negative number',
      );
    }
    return math.sqrt(a);
  }
}
