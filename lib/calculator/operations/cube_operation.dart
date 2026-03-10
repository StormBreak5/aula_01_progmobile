import '../models/calculator_operation.dart';

/// Demonstrates extensibility: computes a³.
///
/// To add this operation: create this file + register below.
/// Zero view file changes required.
final class CubeOperation implements CalculatorOperation {
  @override
  String get symbol => 'x³';
  @override
  String get label => 'Cube';
  @override
  bool get isUnary => true;

  @override
  double execute({required double a, double? b}) => a * a * a;
}
