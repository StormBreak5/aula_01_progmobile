import 'package:flutter/foundation.dart';
import '../models/calculator_operation.dart';

/// Holds the ordered list of registered [CalculatorOperation]s and notifies
/// listeners whenever operations are added.
///
/// The display order of buttons in the UI matches the registration order.
class CalculatorOperationRegistry extends ChangeNotifier {
  final List<CalculatorOperation> _operations = [];

  /// Read-only ordered list of registered operations.
  List<CalculatorOperation> get operations => List.unmodifiable(_operations);

  /// Register a new [CalculatorOperation].
  ///
  /// Silently skips registration if an operation with the same [symbol] is
  /// already registered (no duplicate buttons, no crash).
  void register(CalculatorOperation op) {
    try {
      final alreadyRegistered = _operations.any((o) => o.symbol == op.symbol);
      if (!alreadyRegistered) {
        _operations.add(op);
        notifyListeners();
      }
    } catch (_) {
      // Malformed operation — skip silently, do not crash.
    }
  }
}
