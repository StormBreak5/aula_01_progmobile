import '../models/calculator_operation.dart';

/// Converts a value to its percentage: a ÷ 100.
/// Pure unary — independent of any pending binary operation.
final class PercentOperation implements CalculatorOperation {
  @override
  String get symbol => '%';
  @override
  String get label => 'Percent';
  @override
  bool get isUnary => true;

  @override
  double execute({required double a, double? b}) => a / 100;
}
