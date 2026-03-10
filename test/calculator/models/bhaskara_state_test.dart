import 'package:flutter_test/flutter_test.dart';
import 'package:primeiro_flutter/calculator/models/bhaskara_state.dart';
import 'package:primeiro_flutter/calculator/models/bhaskara_step.dart';

void main() {
  // ── Helper ───────────────────────────────────────────────────────────────
  BhaskaraState makeState() => BhaskaraState();

  /// Confirm three coefficients in sequence.
  void confirm3(BhaskaraState s, double a, double b, double c) {
    // Enter A
    s
      ..clear()
      ..inputRaw(a.toString());
    s.confirm();
    // Enter B
    s
      ..clear()
      ..inputRaw(b.toString());
    s.confirm();
    // Enter C
    s
      ..clear()
      ..inputRaw(c.toString());
    s.confirm();
  }

  // ── Digit input / backspace ───────────────────────────────────────────────
  group('inputDigit / inputDecimal / backspace', () {
    test('inputDigit appends a digit', () {
      final s = makeState();
      s.inputDigit('5');
      expect(s.displayValue, '5');
    });

    test('inputDigit replaces leading zero', () {
      final s = makeState();
      s.inputDigit('3');
      expect(s.displayValue, '3');
    });

    test('inputDecimal appends dot', () {
      final s = makeState();
      s.inputDecimal();
      expect(s.displayValue, '0.');
    });

    test('inputDecimal is idempotent', () {
      final s = makeState();
      s.inputDecimal();
      s.inputDecimal();
      expect(s.displayValue, '0.');
    });

    test('backspace removes last character', () {
      final s = makeState();
      s
        ..inputDigit('1')
        ..inputDigit('2');
      s.backspace();
      expect(s.displayValue, '1');
    });

    test('backspace on single digit resets to 0', () {
      final s = makeState();
      s.inputDigit('5');
      s.backspace();
      expect(s.displayValue, '0');
    });
  });

  // ── US1: Happy path — distinct roots ─────────────────────────────────────
  group('US1 — distinct roots (A=1, B=-5, C=6)', () {
    test('result.delta == 1', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      expect(s.result!.delta, closeTo(1.0, 1e-9));
    });

    test('result.x1 == 3', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      expect(s.result!.x1, closeTo(3.0, 1e-9));
    });

    test('result.x2 == 2', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      expect(s.result!.x2, closeTo(2.0, 1e-9));
    });

    test('result.hasRealRoots == true', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      expect(s.result!.hasRealRoots, isTrue);
    });

    test('step is result', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      expect(s.step, BhaskaraInputStep.result);
    });
  });

  // ── US1: Double root (A=1, B=2, C=1) ────────────────────────────────────
  group('US1 — double root (A=1, B=2, C=1)', () {
    test('result.delta == 0', () {
      final s = makeState();
      confirm3(s, 1, 2, 1);
      expect(s.result!.delta, closeTo(0.0, 1e-9));
    });

    test('result.x1 == -1', () {
      final s = makeState();
      confirm3(s, 1, 2, 1);
      expect(s.result!.x1, closeTo(-1.0, 1e-9));
    });

    test('result.x2 == -1', () {
      final s = makeState();
      confirm3(s, 1, 2, 1);
      expect(s.result!.x2, closeTo(-1.0, 1e-9));
    });
  });

  // ── US2: No real roots (A=1, B=0, C=1) ───────────────────────────────────
  group('US2 — no real roots (A=1, B=0, C=1)', () {
    test('result.delta == -4', () {
      final s = makeState();
      confirm3(s, 1, 0, 1);
      expect(s.result!.delta, closeTo(-4.0, 1e-9));
    });

    test('result.hasRealRoots == false', () {
      final s = makeState();
      confirm3(s, 1, 0, 1);
      expect(s.result!.hasRealRoots, isFalse);
    });

    test('result.x1 is null', () {
      final s = makeState();
      confirm3(s, 1, 0, 1);
      expect(s.result!.x1, isNull);
    });

    test('result.x2 is null', () {
      final s = makeState();
      confirm3(s, 1, 0, 1);
      expect(s.result!.x2, isNull);
    });
  });

  // ── US3: reset() ─────────────────────────────────────────────────────────
  group('US3 — reset()', () {
    test('reset from result state → step == enteringA', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      s.reset();
      expect(s.step, BhaskaraInputStep.enteringA);
    });

    test('reset from result state clears result', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      s.reset();
      expect(s.result, isNull);
    });

    test('reset from result state clears errorMessage', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      s.reset();
      expect(s.errorMessage, isNull);
    });

    test('reset from result state resets displayValue to 0', () {
      final s = makeState();
      confirm3(s, 1, -5, 6);
      s.reset();
      expect(s.displayValue, '0');
    });

    test('reset mid-flow (from enteringB) → step == enteringA', () {
      final s = makeState();
      // Confirm A only
      s.inputDigit('1');
      s.confirm();
      expect(s.step, BhaskaraInputStep.enteringB);
      s.reset();
      expect(s.step, BhaskaraInputStep.enteringA);
    });

    test('reset mid-flow clears coefficientA', () {
      final s = makeState();
      s.inputDigit('1');
      s.confirm();
      s.reset();
      expect(s.coefficientA, isNull);
    });
  });

  // ── Polish: A = 0 guard ──────────────────────────────────────────────────
  group('Polish — A=0 guard', () {
    test('confirming A=0 sets step to result', () {
      final s = makeState();
      // displayValue starts at '0'
      s.confirm();
      expect(s.step, BhaskaraInputStep.result);
    });

    test('confirming A=0 sets errorMessage', () {
      final s = makeState();
      s.confirm();
      expect(s.errorMessage, isNotNull);
      expect(s.errorMessage, contains('zero'));
    });

    test('confirming A=0 leaves result null (no calculation)', () {
      final s = makeState();
      s.confirm();
      expect(s.result, isNull);
    });
  });
}
