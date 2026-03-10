import '../models/calculator_operation.dart';

/// Multiplies two numbers: a × b.
final class MultiplyOperation implements CalculatorOperation {
  @override
  String get symbol => '×';
  @override
  String get label => 'Multiply';
  @override
  bool get isUnary => false;

  @override
  double execute({required double a, double? b}) => a * b!;
}
