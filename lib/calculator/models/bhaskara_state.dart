import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'bhaskara_result.dart';
import 'bhaskara_step.dart';

/// Manages all state for the Bhaskara (quadratic formula) wizard.
///
/// The wizard progresses through [BhaskaraInputStep] stages:
/// [BhaskaraInputStep.enteringA] → [BhaskaraInputStep.enteringB] →
/// [BhaskaraInputStep.enteringC] → [BhaskaraInputStep.result].
///
/// Call [reset] at any point to return to [BhaskaraInputStep.enteringA].
class BhaskaraState extends ChangeNotifier {
  // ── Display ─────────────────────────────────────────────────────────────

  String _displayValue = '0';

  /// Current string shown on the active coefficient input area.
  String get displayValue => _displayValue;

  // ── Wizard step ──────────────────────────────────────────────────────────

  BhaskaraInputStep _step = BhaskaraInputStep.enteringA;

  /// Current step in the coefficient-entry wizard.
  BhaskaraInputStep get step => _step;

  // ── Coefficients ─────────────────────────────────────────────────────────

  double? _coefficientA;
  double? _coefficientB;

  /// Confirmed value of coefficient A (non-null after A is entered and valid).
  double? get coefficientA => _coefficientA;

  /// Confirmed value of coefficient B (non-null after B is entered).
  double? get coefficientB => _coefficientB;

  // ── Result / error ────────────────────────────────────────────────────────

  BhaskaraResult? _result;
  String? _errorMessage;

  /// Computed result. Non-null when [step] == [BhaskaraInputStep.result]
  /// and no domain error occurred.
  BhaskaraResult? get result => _result;

  /// Error message. Non-null when a domain error ocurred (A=0 or similar).
  String? get errorMessage => _errorMessage;

  // ── Helpers ───────────────────────────────────────────────────────────────

  double get _parsedDisplay => double.tryParse(_displayValue) ?? 0.0;

  // ── Input ─────────────────────────────────────────────────────────────────

  /// Append a digit (0–9) to the current display value.
  void inputDigit(String digit) {
    if (_step == BhaskaraInputStep.result) return;
    _displayValue = _displayValue == '0' ? digit : '$_displayValue$digit';
    notifyListeners();
  }

  /// Append a decimal point. Ignored if one is already present.
  void inputDecimal() {
    if (_step == BhaskaraInputStep.result) return;
    if (!_displayValue.contains('.')) {
      _displayValue = '$_displayValue.';
      notifyListeners();
    }
  }

  /// Remove the last entered character.
  void backspace() {
    if (_step == BhaskaraInputStep.result) return;
    if (_displayValue.length <= 1) {
      _displayValue = '0';
    } else {
      _displayValue = _displayValue.substring(0, _displayValue.length - 1);
    }
    notifyListeners();
  }

  /// Reset the display to '0'. Used by test helpers and the clear key.
  void clear() {
    if (_step == BhaskaraInputStep.result) return;
    _displayValue = '0';
    notifyListeners();
  }

  /// Directly set the display to a raw string (used by tests).
  ///
  /// Clears the display first then sets the raw value. Handles negative
  /// values (preceded by '-') transparently.
  void inputRaw(String raw) {
    if (_step == BhaskaraInputStep.result) return;
    _displayValue = raw;
    notifyListeners();
  }

  // ── Confirm ───────────────────────────────────────────────────────────────

  /// Store the current display value for the active coefficient and advance
  /// to the next step.
  ///
  /// On [BhaskaraInputStep.enteringA]: validates that A ≠ 0.
  /// On [BhaskaraInputStep.enteringC]: triggers the calculation.
  void confirm() {
    switch (_step) {
      case BhaskaraInputStep.enteringA:
        _confirmA();
      case BhaskaraInputStep.enteringB:
        _confirmB();
      case BhaskaraInputStep.enteringC:
        _confirmC();
      case BhaskaraInputStep.result:
        break; // no-op
    }
  }

  void _confirmA() {
    final a = _parsedDisplay;
    if (a == 0) {
      _errorMessage = 'A não pode ser zero (equação não é do 2° grau)';
      _step = BhaskaraInputStep.result;
      notifyListeners();
      return;
    }
    _coefficientA = a;
    _displayValue = '0';
    _step = BhaskaraInputStep.enteringB;
    notifyListeners();
  }

  void _confirmB() {
    _coefficientB = _parsedDisplay;
    _displayValue = '0';
    _step = BhaskaraInputStep.enteringC;
    notifyListeners();
  }

  void _confirmC() {
    final c = _parsedDisplay;
    _calculate(a: _coefficientA!, b: _coefficientB!, c: c);
    _step = BhaskaraInputStep.result;
    notifyListeners();
  }

  // ── Reset ─────────────────────────────────────────────────────────────────

  /// Return all state to the initial values and restart from [BhaskaraInputStep.enteringA].
  void reset() {
    _step = BhaskaraInputStep.enteringA;
    _displayValue = '0';
    _coefficientA = null;
    _coefficientB = null;
    _result = null;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Calculation ───────────────────────────────────────────────────────────

  void _calculate({required double a, required double b, required double c}) {
    final delta = b * b - 4 * a * c;
    if (delta < 0) {
      _result = BhaskaraResult.noRoots(delta: delta);
    } else {
      final sqrtDelta = math.sqrt(delta);
      final x1 = (-b + sqrtDelta) / (2 * a);
      final x2 = (-b - sqrtDelta) / (2 * a);
      _result = BhaskaraResult.withRoots(delta: delta, x1: x1, x2: x2);
    }
  }

  // ── Formatting ────────────────────────────────────────────────────────────

  /// Format a double for display (up to 10 significant digits; strips
  /// trailing zeros after the decimal point; exponential for extremes).
  String formatResult(double value) {
    if (value.isInfinite || value.isNaN) return 'Erro';
    if (value.abs() >= 1e10 || (value != 0 && value.abs() < 1e-9)) {
      return value.toStringAsExponential(6);
    }
    String s = value.toStringAsPrecision(10);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '');
      s = s.replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}
