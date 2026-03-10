import '../models/calculator_operation.dart';

/// Subtracts b from a: a - b.
final class SubtractOperation implements CalculatorOperation {
  @override
  String get symbol => '−';
  @override
  String get label => 'Subtract';
  @override
  bool get isUnary => false;

  @override
  double execute({required double a, double? b}) => a - b!;
}
