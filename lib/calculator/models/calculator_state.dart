import 'package:flutter/foundation.dart';
import '../models/calculator_operation.dart';
import '../models/calculator_exception.dart';

/// All runtime state of the calculator.
///
/// Extend [ChangeNotifier] so the UI can listen and rebuild reactively.
class CalculatorState extends ChangeNotifier {
  // ── Display ─────────────────────────────────────────────────────────────

  /// Current string shown on the display.
  String _displayValue = '0';
  String get displayValue => _displayValue;

  // ── Pending operation ────────────────────────────────────────────────────

  double? _firstOperand;
  double? get firstOperand => _firstOperand;

  CalculatorOperation? _pendingOperation;
  CalculatorOperation? get pendingOperation => _pendingOperation;

  // ── Status flags ─────────────────────────────────────────────────────────

  bool _isError = false;
  bool get isError => _isError;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  /// True after `=` is pressed; next digit tap resets the display.
  bool _isResultState = false;
  bool get isResultState => _isResultState;

  // ── Helpers ───────────────────────────────────────────────────────────────

  double get _parsedDisplay => double.tryParse(_displayValue) ?? 0.0;

  void _setError(String message) {
    _isError = true;
    _errorMessage = message;
    _firstOperand = null;
    _pendingOperation = null;
    _isResultState = false;
    notifyListeners();
  }

  void _clearError() {
    _isError = false;
    _errorMessage = '';
  }

  // ── Input ─────────────────────────────────────────────────────────────────

  /// Append a digit (0-9) to the current display value.
  void inputDigit(String digit) {
    _clearError();
    if (_isResultState) {
      _displayValue = digit;
      _isResultState = false;
    } else {
      _displayValue = _displayValue == '0' ? digit : '$_displayValue$digit';
    }
    notifyListeners();
  }

  /// Append a decimal point. Ignored if one is already present.
  void inputDecimal() {
    _clearError();
    if (_isResultState) {
      _displayValue = '0.';
      _isResultState = false;
      notifyListeners();
      return;
    }
    if (!_displayValue.contains('.')) {
      _displayValue = '$_displayValue.';
      notifyListeners();
    }
  }

  /// Reset all state to initial values.
  void clear() {
    _displayValue = '0';
    _firstOperand = null;
    _pendingOperation = null;
    _isError = false;
    _errorMessage = '';
    _isResultState = false;
    notifyListeners();
  }

  /// Remove the last entered character. Only active during entry (not error/result).
  void backspace() {
    if (_isError || _isResultState) return;
    if (_displayValue.length <= 1) {
      _displayValue = '0';
    } else {
      _displayValue = _displayValue.substring(0, _displayValue.length - 1);
    }
    notifyListeners();
  }

  // ── Operations ────────────────────────────────────────────────────────────

  /// Store the current display as the first operand and queue a binary operation.
  void applyBinaryOperation(CalculatorOperation op) {
    if (_isError) return;
    // If there's already a pending op, compute it first (chaining).
    if (_pendingOperation != null && !_isResultState) {
      computeResult();
      if (_isError) return;
    }
    _firstOperand = _parsedDisplay;
    _pendingOperation = op;
    _isResultState = true;
    notifyListeners();
  }

  /// Compute the result of the pending binary operation.
  void computeResult() {
    if (_pendingOperation == null || _firstOperand == null) return;
    try {
      final result = _pendingOperation!.execute(
        a: _firstOperand!,
        b: _parsedDisplay,
      );
      _displayValue = _formatResult(result);
      _isResultState = true;
      _pendingOperation = null;
      _firstOperand = null;
      notifyListeners();
    } on CalculatorException catch (e) {
      _setError(e.message);
    }
  }

  /// Apply a unary operation immediately to the current display value.
  void applyUnaryOperation(CalculatorOperation op) {
    if (_isError) return;
    try {
      final result = op.execute(a: _parsedDisplay);
      _displayValue = _formatResult(result);
      _isResultState = true;
      notifyListeners();
    } on CalculatorException catch (e) {
      _setError(e.message);
    }
  }

  // ── Formatting ────────────────────────────────────────────────────────────

  /// Format a double for display: up to 10 significant digits; removes
  /// trailing zeros after the decimal point.
  String _formatResult(double value) {
    if (value.isInfinite || value.isNaN) {
      throw CalculatorException('Invalid result');
    }
    // Use exponential notation for very large or very small values.
    if (value.abs() >= 1e10 || (value != 0 && value.abs() < 1e-9)) {
      return value.toStringAsExponential(6);
    }
    // Up to 10 significant digits, strip trailing zeros.
    String s = value.toStringAsPrecision(10);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '');
      s = s.replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}
