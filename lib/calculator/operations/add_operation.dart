import '../models/calculator_operation.dart';

/// Adds two numbers: a + b.
final class AddOperation implements CalculatorOperation {
  @override
  String get symbol => '+';
  @override
  String get label => 'Add';
  @override
  bool get isUnary => false;

  @override
  double execute({required double a, double? b}) => a + b!;
}
