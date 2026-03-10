import '../models/calculator_operation.dart';

/// Negates the current value: -a.
final class NegateOperation implements CalculatorOperation {
  @override
  String get symbol => '±';
  @override
  String get label => 'Negate';
  @override
  bool get isUnary => true;

  @override
  double execute({required double a, double? b}) => -a;
}
