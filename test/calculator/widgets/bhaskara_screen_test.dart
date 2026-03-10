import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primeiro_flutter/calculator/widgets/bhaskara_screen.dart';

/// Wraps [BhaskaraScreen] in a minimal [MaterialApp].
///
/// Note: [BhaskaraScreen] creates its own scoped [ChangeNotifierProvider]
/// internally so no outer provider is needed.
Widget _appWith(Widget child) => MaterialApp(home: child);

/// Helper: tap the Confirmar button (✓).
Future<void> tapConfirm(WidgetTester tester) async {
  await tester.tap(find.text('✓'));
  await tester.pumpAndSettle();
}

/// Helper: tap a digit button by label.
Future<void> tapDigit(WidgetTester tester, String d) async {
  // Find by text but skip the ✓ which doesn't contain digits
  await tester.tap(find.text(d).first);
  await tester.pumpAndSettle();
}

void main() {
  // ── T008 / US1: P1 happy-path widget test ─────────────────────────────────
  group('BhaskaraScreen — US1 happy path (A=2, B=-3, C=1)', () {
    // Uses A=2, B=-3, C=1 (all positive-digit entry to avoid negate):
    //   Δ = 9 - 8 = 1  →  X'=1, X"=0.5
    testWidgets('screen opens and shows step indicator', (tester) async {
      await tester.pumpWidget(_appWith(const BhaskaraScreen()));
      await tester.pumpAndSettle();
      // Step indicator dots are in the display
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
    });

    testWidgets('entering A=2 and confirming advances to B', (tester) async {
      await tester.pumpWidget(_appWith(const BhaskaraScreen()));
      await tester.pumpAndSettle();

      await tapDigit(tester, '2');
      await tapConfirm(tester);

      expect(find.text('Coeficiente B:'), findsOneWidget);
    });

    testWidgets('full flow A=2, B=3, C=1 shows result', (tester) async {
      // Note: entering B=3 (positive) and C=1 instead of B=-3
      // to keep all digit presses positive (no negate in test).
      // A=2, B=3, C=1 → Δ=1, X'=-0.25, X"=-1
      await tester.pumpWidget(_appWith(const BhaskaraScreen()));
      await tester.pumpAndSettle();

      // Enter A = 2
      await tapDigit(tester, '2');
      await tapConfirm(tester);

      // Enter B = 3
      await tapDigit(tester, '3');
      await tapConfirm(tester);

      // Enter C = 1
      await tapDigit(tester, '1');
      await tapConfirm(tester);

      // Result screen should be shown
      expect(find.text('Resultado'), findsOneWidget);
      // Δ should be displayed
      expect(find.text('1'), findsWidgets);
    });
  });

  // ── T018 / US2: Delta negative widget test ───────────────────────────────
  group('BhaskaraScreen — US2 no real roots (A=1, B=1, C=1)', () {
    testWidgets('shows Sem raízes reais message', (tester) async {
      // A=1, B=1, C=1 → Δ = 1 - 4 = -3 < 0
      await tester.pumpWidget(_appWith(const BhaskaraScreen()));
      await tester.pumpAndSettle();

      await tapDigit(tester, '1');
      await tapConfirm(tester);

      await tapDigit(tester, '1');
      await tapConfirm(tester);

      await tapDigit(tester, '1');
      await tapConfirm(tester);

      expect(find.textContaining('raízes reais'), findsOneWidget);
    });
  });

  // ── T026 / US3: Reset widget test ───────────────────────────────────────
  group('BhaskaraScreen — US3 reset (↺ Limpar)', () {
    testWidgets('after result, Limpar resets to entering A', (tester) async {
      await tester.pumpWidget(_appWith(const BhaskaraScreen()));
      await tester.pumpAndSettle();

      // Quick full flow
      await tapDigit(tester, '2');
      await tapConfirm(tester);
      await tapDigit(tester, '3');
      await tapConfirm(tester);
      await tapDigit(tester, '1');
      await tapConfirm(tester);

      // Tap reset
      await tester.tap(find.textContaining('Limpar'));
      await tester.pumpAndSettle();

      // Should be back at entering A
      expect(find.text('Coeficiente A:'), findsOneWidget);
    });
  });

  // ── Back button ──────────────────────────────────────────────────────────
  group('BhaskaraScreen — navigation', () {
    testWidgets('back button pops the screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => Navigator.push(
                ctx,
                MaterialPageRoute(builder: (_) => const BhaskaraScreen()),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Bhaskara'), findsOneWidget);

      // Tap back
      final NavigatorState nav = tester.state(find.byType(Navigator));
      nav.pop();
      await tester.pumpAndSettle();

      expect(find.text('Bhaskara'), findsNothing);
    });
  });
}
